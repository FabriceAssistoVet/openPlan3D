
# Build stage
FROM node:24-alpine AS builder

WORKDIR /app

COPY package.json package-lock.json ./

ENV NODE_ENV=production
ENV NPM_CONFIG_INCLUDE=dev

RUN npm ci --include=dev

COPY . .

RUN npm run build

# Production stage
FROM node:24-alpine AS production

WORKDIR /app

ENV NODE_ENV=production
ENV HOST=0.0.0.0
ENV PORT=3000

COPY package.json package-lock.json ./

RUN npm ci --omit=dev --ignore-scripts \
    && npm cache clean --force

COPY --from=builder /app/build ./build

EXPOSE 3000

CMD ["node", "build"]

# Stage 1: Build
FROM node:12-alpine AS builder

WORKDIR /app

COPY package*.json ./

RUN npm ci

COPY . .

RUN npm run build

# Stage 2: Production
FROM node:12-alpine

WORKDIR /app

RUN apk add --no-cache dumb-init

COPY package*.json ./

RUN npm ci --only=production && npm cache clean --force

COPY --from=builder /app/dist ./dist

RUN mkdir -p /app/data && chown -R node:node /app/data

ENV NODE_ENV=production
ENV PORT=3000
ENV DB_PATH=/app/data/database
ENV JWT_EXPIRATION=30m
ENV REFRESH_TOKEN_EXPIRATION=1d
ENV CORS_ORIGIN=http://localhost:3000

EXPOSE 3000

USER node

CMD ["dumb-init", "node", "dist/main"]

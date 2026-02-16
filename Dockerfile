# Multi-stage build for production
FROM node:18-alpine AS frontend-build
WORKDIR /app/frontend
COPY frontend/package*.json ./
RUN npm ci --only=production
COPY frontend/ ./
RUN npm run build

FROM node:18-alpine AS backend-build
WORKDIR /app/backend
COPY backend/package*.json ./
RUN npm ci --only=production
COPY backend/ ./

FROM node:18-alpine
WORKDIR /app
RUN addgroup -g 1001 -S nodejs && adduser -S nodejs -u 1001
COPY --from=backend-build --chown=nodejs:nodejs /app/backend ./
COPY --from=frontend-build --chown=nodejs:nodejs /app/frontend/build ./frontend/build
USER nodejs
EXPOSE 4000
ENV NODE_ENV=production
CMD ["node", "server.js"]

# Build from the repository root, so brand.json comes along:
#   docker build -f backend/Dockerfile -t brewline .
FROM node:22-alpine
WORKDIR /srv/backend
ENV NODE_ENV=production
COPY backend/package.json backend/package-lock.json ./
RUN npm ci --omit=dev
COPY backend/migrations migrations
COPY backend/public public
COPY backend/views views
COPY backend/src src
COPY brand*.json /srv/
USER node
EXPOSE 3000
HEALTHCHECK --interval=30s --timeout=5s --start-period=30s CMD wget -qO- http://127.0.0.1:3000/api/v1/health || exit 1
CMD ["node", "src/server.js"]

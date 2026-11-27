# Build the TypeScript application with the full dependency set.
FROM node:22-alpine AS build
WORKDIR /app

COPY package.json package-lock.json ./
RUN npm ci

COPY tsconfig.json webpack.config.js ./
COPY src ./src
RUN npm run compile \
    && npx tsc -p tsconfig.json --outDir dist --rootDir src \
      --module commonjs --moduleResolution node --esModuleInterop --skipLibCheck \
    && mkdir -p dist/server \
    && cp -R dist/views dist/public dist/server/

# Keep only production dependencies and compiled server assets in runtime.
FROM node:22-alpine AS production-deps
WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci --omit=dev && npm cache clean --force

FROM node:22-alpine AS runtime
ENV NODE_ENV=production \
    PORT=3000 \
    HOST=0.0.0.0 \
    DATA_FILE=/app/data.json
WORKDIR /app

COPY --from=production-deps --chown=node:node /app/node_modules ./node_modules
COPY --from=build --chown=node:node /app/dist ./dist
COPY --chown=node:node package.json ./package.json

USER node
EXPOSE 3000
CMD ["node", "dist/server/container.js"]

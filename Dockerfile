FROM node:22-alpine AS build
RUN apk add --no-cache git libc6-compat
WORKDIR /app
COPY package*.json ./
# --ignore-scripts: the postinstall step needs the project files, which aren't copied yet
RUN npm ci --ignore-scripts
COPY . .
ENV NEXT_TELEMETRY_DISABLED=1
RUN npm run build

FROM node:22-alpine
WORKDIR /app
ENV NODE_ENV=production NEXT_TELEMETRY_DISABLED=1 HOSTNAME=0.0.0.0 PORT=3000
# The Node image can lag behind Alpine, so install Alpine's security fixes here.
RUN apk upgrade --no-cache
RUN addgroup -S app && adduser -S app -G app
# The site only needs node. Leaving out npm, corepack and yarn also leaves out their security holes.
RUN rm -rf /usr/local/lib/node_modules /opt/yarn-* /usr/local/bin/npm /usr/local/bin/npx /usr/local/bin/corepack /usr/local/bin/yarn /usr/local/bin/yarnpkg
COPY --from=build --chown=app:app /app/.next/standalone ./
COPY --from=build --chown=app:app /app/.next/static ./.next/static
COPY --from=build --chown=app:app /app/public ./public
USER app
EXPOSE 3000
CMD ["node", "server.js"]

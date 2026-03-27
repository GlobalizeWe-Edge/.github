FROM node:20-alpine
WORKDIR /app
RUN addgroup -g 1001 -S gw && adduser -S gw -u 1001
COPY package.json pnpm-lock.yaml ./
RUN corepack enable && pnpm install --frozen-lockfile --prod
COPY . .
RUN mkdir -p /app/data && chown -R gw:gw /app
USER gw
EXPOSE 3002
ENV PORT=3002 NODE_ENV=production HOST=0.0.0.0
CMD ["node", "dist/index.js"]

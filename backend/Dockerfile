FROM node:22.23.5-alpine3.24

ARG VERSION=dev
# OCI standard labels
LABEL org.opencontainers.image.title="tasklist-api" \
      org.opencontainers.image.description="TaskList REST API" \
      org.opencontainers.image.source="https://github.com/vysnezil/TaskList" \
      org.opencontainers.image.version="${VERSION}"

ENV NODE_ENV=production
WORKDIR /app

COPY package*.json ./
RUN npm install --omit=dev --no-audit --no-fund && npm cache clean --force

COPY server.js ./

USER node
# port by default
EXPOSE 8080

HEALTHCHECK --interval=15s --timeout=3s --start-period=10s --retries=3 \
  CMD node -e "fetch('http://127.0.0.1:'+(process.env.PORT||8080)+'/healthz').then(r=>process.exit(r.ok?0:1)).catch(()=>process.exit(1))"

CMD ["node", "server.js"]

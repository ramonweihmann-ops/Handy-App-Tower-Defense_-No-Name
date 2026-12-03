# Spieleserver als Container (gebaut aus dem Hauptordner des Repositorys, siehe docker-compose.yml).
# Braucht nur server/ und die gemeinsamen Namensregeln game/data/namensregeln.json (Dockerfile.dockerignore).
FROM node:22-slim

ENV NODE_ENV=production \
    TZ=Europe/Berlin \
    PORT=8080 \
    DB_PATH=/daten/spiel.db \
    BACKUP_DIR=/sicherung

WORKDIR /app/server
COPY server/package.json server/package-lock.json ./
RUN npm ci --omit=dev --no-audit --no-fund && npm cache clean --force
COPY server/src ./src
COPY game/data/namensregeln.json /app/game/data/namensregeln.json

# Nicht als Administrator laufen; Datenbank und Sicherungen gehören dem Benutzer „node“
RUN mkdir -p /daten /sicherung && chown node:node /daten /sicherung
USER node

EXPOSE 8080
HEALTHCHECK --interval=30s --timeout=5s --start-period=15s --retries=3 \
  CMD ["node", "-e", "fetch('http://127.0.0.1:8080/api/status').then(r=>process.exit(r.ok?0:1)).catch(()=>process.exit(1))"]
CMD ["node", "--disable-warning=ExperimentalWarning", "src/main.ts"]

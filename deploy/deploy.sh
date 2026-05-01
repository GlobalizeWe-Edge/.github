#!/usr/bin/env bash
set -euo pipefail

DEPLOY_DIR="/opt/gw/globalizewe"
COMPOSE_FILE="$DEPLOY_DIR/deploy/docker-compose.yml"

echo "==> Pulling latest code..."
cd "$DEPLOY_DIR"
git pull origin main

echo "==> Connecting to gw-net (NPM shared network)..."
docker network create gw-net 2>/dev/null || true

echo "==> Building and restarting containers..."
docker compose -f "$COMPOSE_FILE" build --no-cache
docker compose -f "$COMPOSE_FILE" up -d --remove-orphans

echo "==> Waiting 10s for services to start..."
sleep 10

echo "==> Health checks..."
echo -n "gw-slate-core: "
curl -sf http://localhost:8000/health && echo " OK" || echo " FAIL"
echo -n "console-io:    "
curl -sf http://localhost:3001 && echo " OK" || echo " FAIL"
echo -n "marketing-com: "
curl -sf http://localhost:3000 && echo " OK" || echo " FAIL"
echo -n "iris-runtime:  "
docker exec iris-runtime curl -sf http://localhost:3002/health && echo " OK" || echo " FAIL"

echo ""
echo "==> Container status:"
docker compose -f "$COMPOSE_FILE" ps

echo ""
echo "==> Deploy complete."

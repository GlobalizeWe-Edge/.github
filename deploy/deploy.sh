#!/usr/bin/env bash
set -euo pipefail
DEPLOY_DIR="/opt/gw/globalizewe"
COMPOSE_FILE="deploy/docker-compose.prod.yml"
ENV_FILE="deploy/.env.production"
NETWORK="gw-net"
cd "$DEPLOY_DIR"
if [ ! -f "$ENV_FILE" ]; then
  echo "ERROR: $ENV_FILE not found."
  echo "  cp deploy/.env.production.example deploy/.env.production"
  echo "  nano deploy/.env.production"
  exit 1
fi
echo "=== Step 0: Ensure gw-net ==="
docker network inspect "$NETWORK" >/dev/null 2>&1 || docker network create "$NETWORK"
echo "=== Step 1: Connect NPM to gw-net ==="
NPM_CONTAINER=$(docker ps --format '{{.Names}}' | grep -iE 'nginx|npm' | head -1)
if [ -n "$NPM_CONTAINER" ]; then
  docker network connect "$NETWORK" "$NPM_CONTAINER" 2>/dev/null || echo "$NPM_CONTAINER already on $NETWORK"
fi
echo "=== Step 2: Build and deploy ==="
docker compose -f "$COMPOSE_FILE" up -d --build --remove-orphans
echo "=== Step 3: Health check ==="
sleep 8
for svc in console-io:3000 gw-slate-core:8000 iris-runtime:3002; do
  name="${svc%%:*}"; port="${svc##*:}"
  if docker exec "$name" wget -q --spider "http://localhost:$port/health" 2>/dev/null || docker exec "$name" wget -q --spider "http://localhost:$port" 2>/dev/null; then
    echo "[OK] $name"
  else
    echo "[FAIL] $name -- docker logs $name --tail 30"
  fi
done
echo "=== Deploy complete ==="

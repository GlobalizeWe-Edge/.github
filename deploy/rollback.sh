#!/usr/bin/env bash
set -euo pipefail

DEPLOY_DIR="/opt/gw/globalizewe"
COMPOSE_FILE="$DEPLOY_DIR/deploy/docker-compose.yml"
COMMIT="${1:-HEAD~1}"

echo "==> Rolling back to: $COMMIT"
cd "$DEPLOY_DIR"
git checkout "$COMMIT"

echo "==> Rebuilding containers..."
docker compose -f "$COMPOSE_FILE" build --no-cache
docker compose -f "$COMPOSE_FILE" up -d --remove-orphans

echo "==> Waiting 10s..."
sleep 10

echo "==> Container status:"
docker compose -f "$COMPOSE_FILE" ps

echo "==> Rollback complete. To return to latest: git checkout main && bash deploy/deploy.sh"

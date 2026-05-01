# Hostinger Browser Terminal - Exact Deploy Commands

## First-Time Setup

```bash
cd /opt/gw/globalizewe
git status
ls deploy/
cp deploy/.env.production.template deploy/.env.production
nano deploy/.env.production
# Fill in all CHANGE_ME values

docker network create gw-net 2>/dev/null || true

NPM_CONTAINER=$(docker ps --format '{{.Names}}' | grep -i npm | head -1)
echo "NPM container: $NPM_CONTAINER"
docker network connect gw-net "$NPM_CONTAINER" 2>/dev/null || true

docker compose -f deploy/docker-compose.yml build --no-cache
docker compose -f deploy/docker-compose.yml up -d

docker compose -f deploy/docker-compose.yml ps
docker network inspect gw-net --format '{{range .Containers}}{{.Name}} {{end}}'
```

## Subsequent Deploys (one-liner)

```bash
cd /opt/gw/globalizewe && git pull origin main && docker compose -f deploy/docker-compose.yml build --no-cache && docker compose -f deploy/docker-compose.yml up -d --remove-orphans && sleep 10 && docker compose -f deploy/docker-compose.yml ps
```

## Smoke Tests

```bash
curl -sf http://localhost:8000/health && echo "slate OK" || echo "slate FAIL"
curl -sf http://localhost:3001 && echo "console OK" || echo "console FAIL"
curl -sf http://localhost:3000 && echo "marketing OK" || echo "marketing FAIL"
docker exec iris-runtime curl -sf http://localhost:3002/health && echo "iris OK" || echo "iris FAIL"

curl -sf https://globalizewe.io && echo "globalizewe.io OK" || echo "FAIL"
curl -sf https://api.globalizewe.io/health && echo "api.globalizewe.io OK" || echo "FAIL"
```

## Rollback

```bash
cd /opt/gw/globalizewe
git log --oneline -5
git checkout <COMMIT_HASH>
docker compose -f deploy/docker-compose.yml build --no-cache
docker compose -f deploy/docker-compose.yml up -d --remove-orphans

# Return to latest
git checkout main
bash deploy/deploy.sh
```

## View Logs

```bash
docker compose -f deploy/docker-compose.yml logs -f
docker compose -f deploy/docker-compose.yml logs -f gw-slate-core
docker compose -f deploy/docker-compose.yml logs -f console-io
docker compose -f deploy/docker-compose.yml logs -f iris-runtime
```

## Emergency Stop

```bash
docker compose -f deploy/docker-compose.yml down
```

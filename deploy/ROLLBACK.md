# Quick restart: docker compose -f deploy/docker-compose.prod.yml down && docker compose -f deploy/docker-compose.prod.yml up -d
# Full rebuild:  docker compose -f deploy/docker-compose.prod.yml up -d --build --remove-orphans
# Nuclear:       docker compose -f deploy/docker-compose.prod.yml down -v && docker compose -f deploy/docker-compose.prod.yml up -d --build

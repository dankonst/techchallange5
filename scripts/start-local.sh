#!/bin/sh
set -eu

project_root="$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)"
cd "$project_root"

command -v docker >/dev/null 2>&1 || {
  echo "Docker não encontrado." >&2
  exit 1
}

docker info >/dev/null

if [ ! -f .env ]; then
  echo "Arquivo .env ausente. Copie .env.example para .env." >&2
  exit 1
fi

docker compose config --quiet
docker compose build
docker compose up --detach --wait --wait-timeout "${WAIT_TIMEOUT_SECONDS:-240}"
docker compose ps

echo "NGO:       http://localhost:8081"
echo "Donation:  http://localhost:8082"
echo "Volunteer: http://localhost:8083"

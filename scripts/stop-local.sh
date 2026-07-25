#!/bin/sh
set -eu

project_root="$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)"
cd "$project_root"

case "${1:-}" in
  "")
    docker compose down
    echo "Volumes preservados. Use --volumes somente para um reset explícito."
    ;;
  --volumes)
    echo "Remoção explícita de volumes solicitada."
    docker compose down --volumes
    ;;
  *)
    echo "Uso: $0 [--volumes]" >&2
    exit 2
    ;;
esac

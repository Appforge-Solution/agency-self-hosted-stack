#!/usr/bin/env bash
set -euo pipefail

# Generic deployment helper for any service in agency-self-hosted-stack.
# Works on Ploi, Laravel Forge, Coolify, or any Docker host.
#
# Usage:
#   ./scripts/deploy.sh glitchtip
#   ./scripts/deploy.sh uptime-kuma --no-pull-git
#   ./scripts/deploy.sh glitchtip --prune

SERVICE="${1:-}"
shift || true

NO_GIT_PULL=false
DO_PRUNE=false

for arg in "$@"; do
  case "$arg" in
    --no-pull-git) NO_GIT_PULL=true ;;
    --prune) DO_PRUNE=true ;;
    *)
      echo "Unknown option: $arg" >&2
      exit 1
      ;;
  esac
done

if [[ -z "$SERVICE" ]]; then
  echo "Usage: $0 <service> [--no-pull-git] [--prune]" >&2
  echo "Available services: glitchtip, uptime-kuma, serpbear, changedetection, privatebin" >&2
  exit 1
fi

ROOT_DIR="${DEPLOY_DIR:-${FORGE_SITE_PATH:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}}"
SERVICE_DIR="${ROOT_DIR}/${SERVICE}"

if [[ ! -f "${SERVICE_DIR}/compose.yml" ]]; then
  echo "Error: ${SERVICE_DIR}/compose.yml not found." >&2
  exit 1
fi

if [[ ! -f "${SERVICE_DIR}/.env" ]]; then
  echo "Error: ${SERVICE_DIR}/.env is missing. Copy .env.example to .env and configure real secrets first." >&2
  exit 1
fi

if grep -qE 'change_me|REPLACE_WITH_' "${SERVICE_DIR}/.env"; then
  echo "Error: ${SERVICE_DIR}/.env still contains placeholder secrets (change_me / REPLACE_WITH_). Replace them before deploying." >&2
  exit 1
fi

if [[ "$NO_GIT_PULL" == "false" && -d "${ROOT_DIR}/.git" ]]; then
  BRANCH="${DEPLOY_BRANCH:-${FORGE_SITE_BRANCH:-main}}"
  echo "[deploy] Pulling latest changes from branch ${BRANCH}..."
  git -C "$ROOT_DIR" pull --ff-only origin "$BRANCH"
fi

echo "[deploy] Pulling Docker images for ${SERVICE}..."
docker compose -f "${SERVICE_DIR}/compose.yml" --env-file "${SERVICE_DIR}/.env" pull

echo "[deploy] Starting ${SERVICE}..."
docker compose -f "${SERVICE_DIR}/compose.yml" --env-file "${SERVICE_DIR}/.env" up -d --remove-orphans

if [[ "$SERVICE" == "glitchtip" ]]; then
  echo "[deploy] Checking GlitchTip migration exit logs..."
  docker compose -f "${SERVICE_DIR}/compose.yml" --env-file "${SERVICE_DIR}/.env" logs --tail=30 migrate || true
fi

if [[ "$DO_PRUNE" == "true" ]]; then
  echo "[deploy] Pruning dangling Docker images (--prune requested)..."
  docker image prune -f
fi

echo "[deploy] ${SERVICE} deployment complete."

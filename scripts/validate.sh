#!/usr/bin/env bash
set -euo pipefail

# Validate every service's compose.yml using Docker Compose.

if ! command -v docker >/dev/null 2>&1 || ! docker compose version >/dev/null 2>&1; then
  echo "FAIL: Docker Compose v2 is required for authoritative compose validation." >&2
  exit 1
fi

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SERVICES=(glitchtip uptime-kuma serpbear changedetection privatebin)

for svc in "${SERVICES[@]}"; do
  dir="${ROOT_DIR}/${svc}"
  if [[ ! -f "${dir}/compose.yml" ]]; then
    echo "FAIL: Missing ${dir}/compose.yml" >&2
    exit 1
  fi
  if [[ ! -f "${dir}/.env.example" ]]; then
    echo "FAIL: Missing ${dir}/.env.example" >&2
    exit 1
  fi

  docker compose -f "${dir}/compose.yml" --env-file "${dir}/.env.example" config --quiet
  echo "OK [docker compose config]: ${svc}"
done

echo "All ${#SERVICES[@]} services validated cleanly."

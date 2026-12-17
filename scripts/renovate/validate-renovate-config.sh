#!/usr/bin/env bash
set -Eeuo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
REPO_ROOT="$(realpath -m "${SCRIPT_DIR}/../..")"
CWD=$(pwd)
trap 'cd "${CWD}"' EXIT

RENOVATE_CONFIG="${RENOVATE_CONFIG:-renovate.json}"

cd "${REPO_ROOT}"

echo "Validating Renovate configuration"
echo "Repository: ${REPO_ROOT}"
echo "Config: ${RENOVATE_CONFIG}"
echo

docker run --rm \
  --volume "${REPO_ROOT}:/workspace:ro" \
  --workdir /workspace \
  renovate/renovate:latest \
  renovate-config-validator \
  --strict \
  "${RENOVATE_CONFIG}"

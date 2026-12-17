#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
REPO_ROOT=$(realpath -m "${SCRIPT_DIR}/../..")

CWD=$(pwd)
trap 'cd "${CWD}"' EXIT

cd "${REPO_ROOT}"

echo "Running Renovate in Docker with --dry-run=extract"

docker run --rm \
  --volume "$PWD:/workspace" \
  --workdir /workspace \
  --env LOG_LEVEL=debug \
  renovate/renovate:latest \
  --platform=local \
  --dry-run=extract

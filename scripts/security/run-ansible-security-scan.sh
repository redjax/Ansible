#!/usr/bin/env bash
set -Eeuo pipefail

IMAGE="ansible-security-scanner:local"
SCAN_DIR="$(pwd -P)"
REPORT_DIR="${ANSIBLE_SCAN_REPORT_DIR:-${SCAN_DIR}/security-reports}"
REPORT_FILE="${REPORT_DIR}/ansible-security-report.md"
PYTHON_IMG_TAG="3.15-slim"

if ! command -v docker >/dev/null 2>&1; then
  echo "[ERROR] Docker is not installed or not in PATH." >&2
  exit 127
fi

if ! docker info >/dev/null 2>&1; then
  echo "[ERROR] Docker daemon is not running or is inaccessible." >&2
  exit 1
fi

mkdir -p "$REPORT_DIR"

echo "=========================================="
echo " Ansible Security Scanner"
echo "=========================================="
echo "Repository: $SCAN_DIR"
echo "Reports: $REPORT_DIR"
echo

## Build the scanner image if necessary
if ! docker image inspect "$IMAGE" >/dev/null 2>&1; then
  echo "Building scanner Docker image"

  docker build --pull -t "$IMAGE" - <<DOCKERFILE
FROM python:${PYTHON_IMG_TAG}

RUN pip install --no-cache-dir ansible-security-scanner

ENTRYPOINT ["ansible-security-scanner"]
DOCKERFILE
fi

echo
echo "Starting security scan"
echo

## Run scanner
set +e

docker run --rm \
  --read-only \
  --tmpfs /tmp:rw,noexec,nosuid,size=64m \
  --workdir /workspace \
  --user "$(id -u):$(id -g)" \
  --mount "type=bind,source=${SCAN_DIR},target=/workspace,readonly" \
  --mount "type=bind,source=${REPORT_DIR},target=/reports" \
  "$IMAGE" \
  --directory /workspace \
  --output /reports/ansible-security-report.md \
  "$@"

SCAN_EXIT_CODE=$?

set -e

echo
echo "=========================================="

if [ "$SCAN_EXIT_CODE" -eq 0 ]; then
  echo " Scan completed"
else
  echo " Scan finished with exit code $SCAN_EXIT_CODE"
fi

echo "=========================================="
echo "Report: $REPORT_FILE"

exit "$SCAN_EXIT_CODE"

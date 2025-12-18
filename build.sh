#!/usr/bin/env bash
set -euo pipefail

# Image name/tag
IMAGE_NAME="${IMAGE_NAME:-codex-ds}"
IMAGE_TAG="${IMAGE_TAG:-bookworm}"
PYTHON_VERSION="${PYTHON_VERSION:-3.12}"

# User mapping (host -> container)
USER_UID="${USER_UID:-$(id -u)}"
USER_GID="${USER_GID:-$(id -g)}"
USERNAME="${USERNAME:-codex}"

DOCKER_BIN="${DOCKER_BIN:-docker}"

echo "Building ${IMAGE_NAME}:${IMAGE_TAG}"
echo "  PYTHON_VERSION=${PYTHON_VERSION}"
echo "  USERNAME=${USERNAME}"
echo "  USER_UID=${USER_UID}"
echo "  USER_GID=${USER_GID}"
echo "  DOCKER_BIN=${DOCKER_BIN}"

"${DOCKER_BIN}" build \
  --build-arg "PYTHON_VERSION=${PYTHON_VERSION}" \
  --build-arg "USERNAME=${USERNAME}" \
  --build-arg "USER_UID=${USER_UID}" \
  --build-arg "USER_GID=${USER_GID}" \
  -t "${IMAGE_NAME}:${IMAGE_TAG}" \
  .

#!/usr/bin/env bash
set -euo pipefail

IMAGE_NAME="${IMAGE_NAME:-codex-ds}"
IMAGE_TAG="${IMAGE_TAG:-bookworm}"
PYTHON_VERSION="${PYTHON_VERSION:-3.12}"
USERNAME="${USERNAME:-codex}"
USER_UID="${USER_UID:-$(id -u)}"
USER_GID="${USER_GID:-$(id -g)}"
DOCKER_BIN="${DOCKER_BIN:-docker}"

echo "Building ${IMAGE_NAME}:${IMAGE_TAG} (python ${PYTHON_VERSION}, ${USERNAME}:${USER_UID}:${USER_GID})"

exec "${DOCKER_BIN}" build \
  --build-arg "PYTHON_VERSION=${PYTHON_VERSION}" \
  --build-arg "USERNAME=${USERNAME}" \
  --build-arg "USER_UID=${USER_UID}" \
  --build-arg "USER_GID=${USER_GID}" \
  -t "${IMAGE_NAME}:${IMAGE_TAG}" \
  .

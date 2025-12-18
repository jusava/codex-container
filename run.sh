#!/usr/bin/env bash
set -euo pipefail

IMAGE_NAME="${IMAGE_NAME:-codex-ds}"
IMAGE_TAG="${IMAGE_TAG:-bookworm}"
DOCKER_BIN="${DOCKER_BIN:-docker}"

# Local project directory to mount
PROJECT_DIR="${PROJECT_DIR:-$HOME/project}"

# Where to persist Codex auth/config on the host
CODEX_DIR_HOST="${CODEX_DIR_HOST:-$HOME/.codex}"

# Username inside container (must match what you built with)
USERNAME="${USERNAME:-codex}"

if [[ ! -d "${PROJECT_DIR}" ]]; then
  echo "ERROR: PROJECT_DIR does not exist: ${PROJECT_DIR}" >&2
  echo "Set PROJECT_DIR to an existing path, e.g.:" >&2
  echo "  PROJECT_DIR=\"$HOME/project\" ./run.sh" >&2
  exit 1
fi

mkdir -p "${CODEX_DIR_HOST}"

RUN_ARGS=(
  --rm
  -it
  -v "${PROJECT_DIR}:/project"
  -w /project
  -v "${CODEX_DIR_HOST}:/home/${USERNAME}/.codex"
)

# Pass through key env vars if present
if [[ -n "${OPENAI_API_KEY:-}" ]]; then
  RUN_ARGS+=( -e "OPENAI_API_KEY=${OPENAI_API_KEY}" )
fi
if [[ -n "${OPENAI_BASE_URL:-}" ]]; then
  RUN_ARGS+=( -e "OPENAI_BASE_URL=${OPENAI_BASE_URL}" )
fi

# Allow extra args to docker run (e.g., --network=host) and/or a command (e.g., codex)
# Example: ./run.sh --network=host -- codex
EXTRA_DOCKER_ARGS=()
EXTRA_CMD=()
SEP_FOUND=0
for arg in "$@"; do
  if [[ "${arg}" == "--" ]]; then
    SEP_FOUND=1
    continue
  fi
  if [[ "${SEP_FOUND}" -eq 0 ]]; then
    EXTRA_DOCKER_ARGS+=( "${arg}" )
  else
    EXTRA_CMD+=( "${arg}" )
  fi
done

if [[ "${#EXTRA_CMD[@]}" -eq 0 ]]; then
  EXTRA_CMD=( bash )
fi

exec "${DOCKER_BIN}" run \
  "${EXTRA_DOCKER_ARGS[@]}" \
  "${RUN_ARGS[@]}" \
  "${IMAGE_NAME}:${IMAGE_TAG}" \
  "${EXTRA_CMD[@]}"

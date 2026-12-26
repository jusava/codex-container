#!/usr/bin/env bash
set -euo pipefail

IMAGE_NAME="${IMAGE_NAME:-codex-ds}"
IMAGE_TAG="${IMAGE_TAG:-bookworm}"
DOCKER_BIN="${DOCKER_BIN:-docker}"
PROJECT_DIR="${PROJECT_DIR:-$HOME/project}"
CODEX_DIR_HOST="${CODEX_DIR_HOST:-$HOME/.codex}"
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

[[ -n "${OPENAI_API_KEY:-}" ]] && RUN_ARGS+=( -e OPENAI_API_KEY )
[[ -n "${OPENAI_BASE_URL:-}" ]] && RUN_ARGS+=( -e OPENAI_BASE_URL )

# Extra docker args before --, command after it (default: bash).
EXTRA_DOCKER_ARGS=()
while [[ $# -gt 0 && "${1}" != "--" ]]; do
  EXTRA_DOCKER_ARGS+=( "$1" )
  shift
done
[[ "${1:-}" == "--" ]] && shift
EXTRA_CMD=( "$@" )

if [[ "${#EXTRA_CMD[@]}" -eq 0 ]]; then
  EXTRA_CMD=( bash )
fi

exec "${DOCKER_BIN}" run \
  "${EXTRA_DOCKER_ARGS[@]}" \
  "${RUN_ARGS[@]}" \
  "${IMAGE_NAME}:${IMAGE_TAG}" \
  "${EXTRA_CMD[@]}"

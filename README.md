# codex-container

Docker image + helper scripts for running the OpenAI Codex CLI in an isolated Debian environment with a Python data-science stack preinstalled.

## Prerequisites

- Docker (or another Docker-compatible runtime; set `DOCKER_BIN` accordingly)
- Internet access during `docker build` (apt, npm, uv install)

## Quickstart

Build the image (defaults: `codex-ds:bookworm`, Python `3.12`, UID/GID mapped to your host user):

```bash
./build.sh
```

Run an interactive shell with your project mounted at `/project`:

```bash
PROJECT_DIR="$(pwd)" ./run.sh
```

Run Codex directly:

```bash
OPENAI_API_KEY="..." PROJECT_DIR="$(pwd)" ./run.sh -- codex
```

Codex configuration/auth is persisted on the host at `~/.codex` by default (override with `CODEX_DIR_HOST`).

## What's inside the image

- Debian bookworm-slim base
- `uv` for Python install/venv management
- Python venv at `/opt/venv` (added to `PATH`)
- Common data-science packages: `numpy`, `pandas`, `scipy`, `scikit-learn`, `matplotlib`, `jupyterlab`, `ipykernel`, `polars`, `pyarrow`
- Node + npm and the Codex CLI (`@openai/codex`)
- `tini` as PID 1

## Configuration

`build.sh` environment variables:

- `IMAGE_NAME` (default: `codex-ds`)
- `IMAGE_TAG` (default: `bookworm`)
- `PYTHON_VERSION` (default: `3.12`)
- `USERNAME` (default: `codex`)
- `USER_UID` / `USER_GID` (default: your host UID/GID)
- `DOCKER_BIN` (default: `docker`)

`run.sh` environment variables:

- `PROJECT_DIR` (default: `$HOME/project`) – must exist; mounted to `/project`
- `CODEX_DIR_HOST` (default: `$HOME/.codex`) – persisted as `/home/$USERNAME/.codex`
- `IMAGE_NAME`, `IMAGE_TAG`, `USERNAME`, `DOCKER_BIN` (must match how you built the image)
- `OPENAI_API_KEY`, `OPENAI_BASE_URL` (passed through if set)

Extra `docker run` args can be passed before `--`, and the container command after it:

```bash
./run.sh --network=host -- codex
```

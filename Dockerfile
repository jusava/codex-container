# syntax=docker/dockerfile:1
FROM debian:bookworm-slim

ARG PYTHON_VERSION=3.12
ARG USERNAME=codex
ARG USER_UID=1000
ARG USER_GID=1000

ENV DEBIAN_FRONTEND=noninteractive \
    UV_UNMANAGED_INSTALL=/usr/local/bin \
    UV_CACHE_DIR=/var/cache/uv \
    VENV_PATH=/opt/venv \
    PIP_DISABLE_PIP_VERSION_CHECK=1 \
    PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1

SHELL ["/bin/bash", "-lc"]

# Base OS deps + Node/npm + tini
RUN apt-get update && apt-get install -y --no-install-recommends \
      ca-certificates curl git \
      nodejs npm \
      build-essential pkg-config \
      tini \
    && rm -rf /var/lib/apt/lists/*

# Install uv (unmanaged install to /usr/local/bin)
RUN curl -LsSf https://astral.sh/uv/install.sh | env UV_UNMANAGED_INSTALL="${UV_UNMANAGED_INSTALL}" sh \
    && uv --version

# Install Python via uv + create venv + install common DS tools
RUN mkdir -p "${UV_CACHE_DIR}" \
    && uv python install "${PYTHON_VERSION}" \
    && uv venv "${VENV_PATH}" --python "${PYTHON_VERSION}" \
    && uv pip install --python "${VENV_PATH}/bin/python" \
         numpy pandas scipy scikit-learn matplotlib \
         jupyterlab ipykernel \
         polars pyarrow \
    && "${VENV_PATH}/bin/python" -c "import numpy, pandas, sklearn; print('python ok')"

# Install Codex CLI globally via npm
ARG CODEX_CACHE_BUSTER=1
RUN echo "codex cache buster: ${CODEX_CACHE_BUSTER}" \
    && npm i -g @openai/codex \
    && npm cache clean --force \
    && (codex --version || true)

# Create matching group/user (robust when GID already exists)
RUN set -euxo pipefail; \
    if getent group "${USER_GID}" >/dev/null; then \
      EXISTING_GROUP="$(getent group "${USER_GID}" | cut -d: -f1)"; \
      GROUP_NAME="${EXISTING_GROUP}"; \
    else \
      groupadd --gid "${USER_GID}" "${USERNAME}"; \
      GROUP_NAME="${USERNAME}"; \
    fi; \
    if id -u "${USER_UID}" >/dev/null 2>&1; then \
      # If UID already exists, we still create USERNAME but with that existing UID is not possible.
      # In normal host-mirroring usage this should not happen. Fail loudly to avoid surprises.
      echo "ERROR: UID ${USER_UID} already exists in the image. Choose a different USER_UID or rebuild cleanly." >&2; \
      exit 1; \
    fi; \
    useradd --uid "${USER_UID}" --gid "${GROUP_NAME}" -m -s /bin/bash "${USERNAME}"

# Prepare mount/work dirs and permissions
RUN mkdir -p /project "${UV_CACHE_DIR}" "${VENV_PATH}" \
    && chown -R "${USER_UID}:${USER_GID}" /project "${UV_CACHE_DIR}" "${VENV_PATH}"

ENV PATH="${VENV_PATH}/bin:/usr/local/bin:${PATH}"
WORKDIR /project
USER ${USERNAME}

ENTRYPOINT ["/usr/bin/tini","--"]
CMD ["bash"]

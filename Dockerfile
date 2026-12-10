# marimo server for this repo. The image holds only the environment (everything in uv.lock);
# docker-compose.yml mounts the repo at /workspace. Rebuild after changing dependencies.
FROM ghcr.io/astral-sh/uv:0.9.11-python3.12-bookworm-slim

# git: l0bnb is a git dependency. g++: coxdev and glmstar have no linux/arm64 wheels.
RUN apt-get update && apt-get install -y --no-install-recommends git g++ \
    && rm -rf /var/lib/apt/lists/*

# Non-root (UID 1000), so files the server writes into the mounted repo aren't owned by root.
RUN useradd -m marimo && install -d -o marimo /opt/venv /home/marimo/.cache
USER marimo

# The venv lives outside /workspace, where the mount would hide it.
ENV UV_PROJECT_ENVIRONMENT=/opt/venv PATH=/opt/venv/bin:$PATH
WORKDIR /workspace
COPY pyproject.toml uv.lock ./
RUN uv sync --frozen --no-cache

# Set MARIMO_TOKEN_PASSWORD for a fixed password; without it marimo prints a random token.
CMD ["sh", "-c", "exec marimo edit --host 0.0.0.0 --port 2718 --headless --no-sandbox ${MARIMO_TOKEN_PASSWORD:+--token-password \"$MARIMO_TOKEN_PASSWORD\"}"]

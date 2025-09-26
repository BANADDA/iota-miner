# CUDA runtime on Ubuntu 22.04 (Jammy)
FROM nvidia/cuda:12.1.1-cudnn8-runtime-ubuntu22.04

ENV DEBIAN_FRONTEND=noninteractive \
    PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PIP_NO_CACHE_DIR=1 \
    # overridable defaults
    WALLET_NAME=default \
    HOTKEY_NAME=default \
    NETUID=9 \
    CHAIN=finney \
    HF_TOKEN= \
    SUBTENSOR_ENDPOINT=

# System deps
RUN apt-get update && apt-get install -y --no-install-recommends \
    python3 python3-venv python3-pip git curl ca-certificates \
    && rm -rf /var/lib/apt/lists/*

# Copy entrypoint first and set permissions while still root
COPY docker/entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

# Create non-root user
RUN useradd -ms /bin/bash miner
WORKDIR /app
COPY . /app

# Set permissions while still root
RUN chmod +x /app/setup.sh || true && \
    chmod +x /app/start_miner.sh || true && \
    chown -R miner:miner /app

# Switch to non-root user
USER miner

# Python venv for the miner
RUN python3 -m venv /app/.venv && . /app/.venv/bin/activate && \
    pip install --upgrade pip && \
    # Install bittensor CLI and miner deps if any
    pip install "bittensor" && \
    if [ -f requirements.txt ]; then pip install -r requirements.txt; fi

ENV PATH="/app/.venv/bin:${PATH}"

# Expose a generic metrics/health port if your miner uses one (optional)
EXPOSE 8080

ENTRYPOINT ["/entrypoint.sh"]

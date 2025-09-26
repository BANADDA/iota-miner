#!/usr/bin/env bash
set -euo pipefail

echo "[entrypoint] Starting miner container..."

# Optional: write HF token for huggingface-cli if provided
if [[ -n "${HF_TOKEN:-}" ]]; then
  mkdir -p "${HOME}/.cache/huggingface"
  echo -n "${HF_TOKEN}" > "${HOME}/.cache/huggingface/token"
  chmod 600 "${HOME}/.cache/huggingface/token"
  echo "[entrypoint] HF token configured."
fi

# If a Subtensor endpoint is supplied, export it so scripts can pick it up
if [[ -n "${SUBTENSOR_ENDPOINT:-}" ]]; then
  export BT_SUBTENSOR_ENDPOINT="${SUBTENSOR_ENDPOINT}"
  echo "[entrypoint] Using subtensor endpoint: ${SUBTENSOR_ENDPOINT}"
fi

# Show wallet/hotkey for debug (safe names only, not secrets)
echo "[entrypoint] Wallet: ${WALLET_NAME} | Hotkey: ${HOTKEY_NAME} | Netuid: ${NETUID} | Chain: ${CHAIN}"

# Run setup (idempotent; should not require interactive input)
if [[ -x "/app/setup.sh" ]]; then
  echo "[entrypoint] Running setup.sh ..."
  bash /app/setup.sh || echo "[entrypoint] setup.sh returned nonzero; continuing"
fi

# Start miner in foreground so logs stream to stdout
if [[ -x "/app/start_miner.sh" ]]; then
  echo "[entrypoint] Launching miner..."
  exec bash /app/start_miner.sh
else
  echo "[entrypoint] ERROR: /app/start_miner.sh not found or not executable."
  exit 1
fi

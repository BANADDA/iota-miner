# IOTA Miner

Run the IOTA miner using a single Docker command.

## Prerequisites

- NVIDIA GPU with drivers installed
- [Docker](https://docs.docker.com/get-docker/)
- [NVIDIA Container Toolkit](https://docs.nvidia.com/datacenter/cloud-native/container-toolkit/install-guide.html)

## Run the Miner

Pull and run the miner with a single command:

```bash
docker run --gpus all -d \
  --name iota-miner \
  --restart unless-stopped \
  -e WALLET_NAME="your_wallet" \
  -e HOTKEY_NAME="your_hotkey" \
  -e NETUID="9" \
  -e CHAIN="finney" \
  -e HF_TOKEN="your_huggingface_token" \
  -v ~/.bittensor:/home/miner/.bittensor:ro \
  -v ./data:/home/miner/.cache \
  ghcr.io/BANADDA/iota-miner:latest
```

## View Logs

```bash
docker logs -f iota-miner
```

## Stop the Miner

```bash
docker stop iota-miner
```

## Troubleshooting

If the miner doesn't start:
1. Check GPU access: `nvidia-smi`
2. Verify wallet exists: `ls ~/.bittensor/wallets`
3. View logs: `docker logs iota-miner`
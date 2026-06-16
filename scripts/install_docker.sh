#!/usr/bin/env bash
set -euo pipefail

NODE_NAME="${LEASEFORGE_NODE:-kea1}"
CONFIG_DIR="${LEASEFORGE_CONFIG_DIR:-$(pwd)/rendered/${NODE_NAME}}"
COMPOSE_FILE="${LEASEFORGE_COMPOSE_FILE:-deploy/docker/compose.node.yml}"

if ! command -v docker >/dev/null 2>&1; then
  echo "docker not found" >&2
  exit 1
fi
if [[ ! -f "$CONFIG_DIR/kea-dhcp4.conf" ]]; then
  echo "Missing $CONFIG_DIR/kea-dhcp4.conf. Render configs first." >&2
  exit 1
fi

export LEASEFORGE_NODE="$NODE_NAME"
export LEASEFORGE_CONFIG_DIR="$CONFIG_DIR"

echo "Starting LeaseForge Docker node $LEASEFORGE_NODE using $LEASEFORGE_CONFIG_DIR"
docker compose -f "$COMPOSE_FILE" up -d

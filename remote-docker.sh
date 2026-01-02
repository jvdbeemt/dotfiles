#!/bin/bash
set -euo pipefail

echo "=============================="
echo "Setting up secure Docker CLI via SSH context"
echo "=============================="

# --- CONFIGURATION ---
REMOTE_USER="test"          # Your Debian SSH username
REMOTE_HOST="pandora.mgmt.lan"   # IP or hostname of your Debian host
CONTEXT_NAME="remote-docker"
# ----------------------

# 1️⃣ Install Docker CLI if missing
if ! command -v docker >/dev/null 2>&1; then
    echo "Installing Docker CLI via Nix..."
    if command -v nix >/dev/null 2>&1; then
        nix-env -iA nixpkgs.docker
    else
        echo "Nix not found. Please install Nix first: https://nixos.org/nix/install"
        exit 1
    fi
else
    echo "Docker CLI already installed"
fi

# 2️⃣ Create SSH Docker context
if docker context ls --format '{{.Name}}' | grep -q "^${CONTEXT_NAME}$"; then
    echo "Docker context '$CONTEXT_NAME' already exists"
else
    echo "Creating Docker context '$CONTEXT_NAME'..."
    docker context create ${CONTEXT_NAME} --docker "host=ssh://${REMOTE_USER}@${REMOTE_HOST}"
fi

# 3️⃣ Switch to the new context
docker context use ${CONTEXT_NAME}
echo "Switched Docker CLI to context '${CONTEXT_NAME}' pointing to ${REMOTE_USER}@${REMOTE_HOST}"

# 4️⃣ Test connection
echo
echo "Testing Docker connection..."
docker info

echo
echo "✅ Docker CLI setup complete. You are now securely connected to remote Docker host via SSH."


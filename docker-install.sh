#!/bin/bash

# Docker Engine Installation Script for Ubuntu 22.04 LTS
# Run this script on all 3 nodes (node01, node02, node03)
# Usage: sudo bash docker-install.sh

set -e  # Exit on any error

echo "=== Docker Engine Installation for Ubuntu 22.04 LTS ==="
echo "Starting installation process..."

# Update package index
echo "Step 1: Updating package index..."
apt-get update

# Install required packages
echo "Step 2: Installing required packages..."
apt-get install -y \
    ca-certificates \
    curl \
    gnupg \
    lsb-release

# Add Docker's official GPG key
echo "Step 3: Adding Docker's GPG key..."
install -m 0755 -d /etc/apt/keyrings
curl -fsSL https://download.docker.com/linux/ubuntu/gpg | gpg --dearmor -o /etc/apt/keyrings/docker.gpg
chmod a+r /etc/apt/keyrings/docker.gpg

# Add Docker repository
echo "Step 4: Adding Docker repository..."
echo \
  "deb [arch="$(dpkg --print-architecture)" signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/ubuntu \
  "$(. /etc/os-release && echo "$VERSION_CODENAME")" stable" | \
  tee /etc/apt/sources.list.d/docker.list > /dev/null

# Update package index again
echo "Step 5: Updating package index with Docker repository..."
apt-get update

# Install Docker Engine
echo "Step 6: Installing Docker Engine..."
apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin

# Start and enable Docker service
echo "Step 7: Starting Docker service..."
systemctl start docker
systemctl enable docker

# Add current user to docker group (if not root)
if [ "$SUDO_USER" ]; then
    echo "Step 8: Adding user $SUDO_USER to docker group..."
    usermod -aG docker $SUDO_USER
    echo "Note: You'll need to log out and back in for group membership to take effect"
else
    echo "Step 8: Running as root, skipping user group addition"
fi

# Configure Docker daemon for swarm (optimize for production)
echo "Step 9: Configuring Docker daemon..."
mkdir -p /etc/docker
cat > /etc/docker/daemon.json << EOF
{
    "log-driver": "json-file",
    "log-opts": {
        "max-size": "10m",
        "max-file": "3"
    },
    "storage-driver": "overlay2"
}
EOF

# Restart Docker to apply configuration
echo "Step 10: Restarting Docker with new configuration..."
systemctl restart docker

# Verify installation
echo "Step 11: Verifying Docker installation..."
docker --version
docker compose version

# Test Docker with hello-world
echo "Step 12: Testing Docker with hello-world container..."
docker run --rm hello-world

echo ""
echo "=== Docker Installation Complete! ==="
echo "Docker Engine has been successfully installed and configured."
echo ""
echo "Next steps:"
echo "1. If you added a user to docker group, log out and back in"
echo "2. Run this script on all other nodes"
echo "3. Initialize Docker Swarm on node01 (manager)"
echo ""
echo "Useful commands:"
echo "  - Check Docker status: sudo systemctl status docker"
echo "  - View Docker info: docker info"
echo "  - View running containers: docker ps"
echo ""

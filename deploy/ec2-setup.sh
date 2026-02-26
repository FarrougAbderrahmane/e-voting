#!/bin/bash
# Run this on your EC2 instance (Amazon Linux 2 or Ubuntu) to install Docker and Docker Compose
# Usage: curl -sSL <url> | bash   OR   bash ec2-setup.sh

set -e

echo "==> Updating system..."
sudo yum update -y 2>/dev/null || sudo apt-get update -y 2>/dev/null || true

echo "==> Installing Docker..."
if command -v docker &>/dev/null; then
  echo "Docker already installed."
else
  if [ -f /etc/amazon-linux-release ]; then
    sudo yum install -y docker
    sudo systemctl start docker
    sudo systemctl enable docker
    sudo usermod -aG docker $USER
  else
    curl -fsSL https://get.docker.com | sudo sh
    sudo systemctl start docker
    sudo systemctl enable docker
    sudo usermod -aG docker $USER
  fi
fi

echo "==> Installing Docker Compose plugin..."
sudo mkdir -p /usr/local/lib/docker/cli-plugins
sudo curl -sSL "https://github.com/docker/compose/releases/latest/download/docker-compose-$(uname -s)-$(uname -m)" -o /usr/local/lib/docker/cli-plugins/docker-compose
sudo chmod +x /usr/local/lib/docker/cli-plugins/docker-compose

echo "==> Done. Log out and back in (or run 'newgrp docker') so 'docker' runs without sudo."
echo "==> Then clone your repo and run: docker compose up -d --build"

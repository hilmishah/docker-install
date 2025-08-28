# Docker Engine Installation Script

A comprehensive Bash script for installing Docker Engine on Ubuntu 22.04 LTS with production-ready configuration.

## Features

- ✅ Automated Docker Engine installation for Ubuntu 22.04 LTS
- ✅ Production-ready Docker daemon configuration
- ✅ Log rotation setup (10MB max size, 3 files)
- ✅ User group management for non-root access
- ✅ Overlay2 storage driver configuration
- ✅ Complete installation verification
- ✅ Docker Compose plugin included
- ✅ Docker Buildx plugin included

## Prerequisites

- Ubuntu 22.04 LTS server
- Root or sudo privileges
- Internet connection for package downloads

## Usage

### Quick Installation

```bash
# Download and run the script
sudo bash docker-install.sh
```

### Multi-Node Setup

Run this script on each node in your cluster:

```bash
# On node01 (manager)
sudo bash docker-install.sh

# On node02 (worker)
sudo bash docker-install.sh

# On node03 (worker)
sudo bash docker-install.sh
```

## What This Script Does

The installation process consists of 12 automated steps:

1. **Package Index Update** - Updates apt package lists
2. **Install Dependencies** - Installs ca-certificates, curl, gnupg, lsb-release
3. **Add Docker GPG Key** - Securely adds Docker's official GPG key
4. **Add Docker Repository** - Adds Docker's official Ubuntu repository
5. **Refresh Package Lists** - Updates package lists with Docker repository
6. **Install Docker Engine** - Installs Docker CE, CLI, containerd, and plugins
7. **Start Docker Service** - Starts and enables Docker daemon
8. **User Group Setup** - Adds the current user to docker group (if applicable)
9. **Configure Daemon** - Sets up production-ready Docker daemon configuration
10. **Restart Service** - Applies new configuration
11. **Verify Installation** - Checks Docker and Docker Compose versions
12. **Test Installation** - Runs hello-world container to verify functionality

## Docker Daemon Configuration

The script applies the following production-ready configuration in `/etc/docker/daemon.json`:

```json
{
    "log-driver": "json-file",
    "log-opts": {
        "max-size": "10m",
        "max-file": "3"
    },
    "storage-driver": "overlay2"
}
```

### Configuration Details

- **Log Driver**: JSON file format for structured logging
- **Log Rotation**: Maximum 10MB per file, keeps 3 files
- **Storage Driver**: Overlay2 for optimal performance

## Post-Installation Steps

After running the script on all nodes:

### 1. User Group Membership
If you were added to the docker group, log out and back in:
```bash
# Log out and back in, then verify
docker ps
```

### 2. Initialize Docker Swarm (Optional)
On the manager node (node01):
```bash
# Initialize swarm
docker swarm init --advertise-addr <MANAGER-IP>

# Get join tokens
docker swarm join-token worker
docker swarm join-token manager
```

### 3. Join Worker Nodes
On worker nodes, use the join command from step 2.

## Verification Commands

```bash
# Check Docker status
sudo systemctl status docker

# View Docker system information
docker info

# List running containers
docker ps

# Check Docker version
docker --version

# Check Docker Compose version
docker compose version

# Test with hello-world
docker run --rm hello-world
```

## Troubleshooting

### Common Issues

**Permission Denied Error**
```bash
# If you get permission denied after installation
sudo usermod -aG docker $USER
# Then log out and back in
```

**Docker Service Not Starting**
```bash
# Check Docker service status
sudo systemctl status docker

# View Docker logs
sudo journalctl -u docker.service
```

**GPG Key Issues**
```bash
# If GPG key fails to download, check internet connection
curl -fsSL https://download.docker.com/linux/ubuntu/gpg
```

### System Requirements Check

Before installation, verify your system:
```bash
# Check Ubuntu version
lsb_release -a

# Check available disk space (minimum 10GB recommended)
df -h

# Check available memory (minimum 2GB recommended)
free -h
```

## Security Considerations

- Script requires sudo privileges for system modifications
- GPG key verification ensures package authenticity
- Log rotation prevents disk space exhaustion
- Non-root user access via docker group membership

## What's Installed

- **Docker Engine (CE)** - Community Edition container runtime
- **Docker CLI** - Command-line interface
- **containerd** - Container runtime
- **Docker Buildx** - Extended build capabilities
- **Docker Compose** - Multi-container orchestration

## Next Steps

1. **Container Management**: Start deploying your applications
2. **Swarm Mode**: Set up multi-node orchestration
3. **Registry Setup**: Configure private container registry
4. **Monitoring**: Implement container monitoring solutions

## Useful Docker Commands

```bash
# Container management
docker run -d nginx                    # Run container in background
docker ps                             # List running containers
docker stop <container-id>            # Stop container
docker rm <container-id>              # Remove container

# Image management
docker images                         # List images
docker pull ubuntu:22.04             # Pull image
docker rmi <image-id>                 # Remove image

# System maintenance
docker system prune                   # Clean up unused resources
docker logs <container-id>            # View container logs
```

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Contributing

1. Fork the repository
2. Create your feature branch
3. Commit your changes
4. Push to the branch
5. Create a Pull Request

## Support

For issues and questions:
- Create an issue in this repository
- Check Docker official documentation
- Consult Ubuntu community forums
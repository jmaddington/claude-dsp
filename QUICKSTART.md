# Quick Start Guide

## ✅ Build Complete!

Your Ubuntu 24.04 development container with Python 3.13.9, Docker-in-Docker, and Claude Code is ready to use.

## 🚀 Start the Container

```bash
./start-container.sh
```

This script handles everything - it will create, start, or attach to your container automatically.

## 📦 What's Included

| Component | Version | Status |
|-----------|---------|--------|
| Ubuntu | 24.04 LTS | ✅ |
| Python | 3.13.9 | ✅ |
| Node.js | v23.11.1 | ✅ |
| npm | 10.9.2 | ✅ |
| GCC | 13.3.0 | ✅ |
| Docker | 28.5.2 | ✅ |
| Claude Code | 2.0.36 | ✅ |
| Sudo | No password | ✅ |

## 📂 File System Layout

### Inside the Container

```
/app                                    # Project root (read-write)
/workspace/code                         # Your active workspace (read-write)
/reference/autotask-data-warehouse      # Reference repo (read-only)
/reference/IndexOutlookV2               # Reference repo (read-only)
```

### Host Mappings

```
./                          → /app
./code                      → /workspace/code
~/autotask-data-warehouse   → /reference/autotask-data-warehouse (ro)
~/Dev/IndexOutlookV2        → /reference/IndexOutlookV2 (ro)
```

## 🎯 Quick Commands

### Start Working

```bash
# Start the container
./start-container.sh

# Inside the container
cd /workspace/code
python --version
claude --version
```

### Using Docker-in-Docker

```bash
# Inside the container
docker ps
docker run hello-world
docker compose up
```

### Use Sudo (No Password Required)

```bash
# Inside the container
sudo apt-get update
sudo apt-get install <package>
```

## 🔧 Alternative Start Methods

### Using Docker Compose

```bash
docker compose up -d
docker compose exec dev-environment bash
```

### Using Docker Directly

```bash
docker run -it --privileged \
  --name dev-environment \
  -v /var/run/docker.sock:/var/run/docker.sock \
  -v ~/autotask-data-warehouse:/reference/autotask-data-warehouse:ro \
  -v ~/Dev/IndexOutlookV2:/reference/IndexOutlookV2:ro \
  -v "$(pwd)/code":/workspace/code \
  -v "$(pwd)":/app \
  ubuntu-python-dind:latest
```

## 📝 Notes

- **Working Directory**: Do your active development in `/workspace/code`
- **Reference Repos**: Read-only mounts prevent accidental edits
- **Privileged Mode**: Required for Docker-in-Docker functionality
- **User**: Runs as `appuser` (UID 1001) with sudo access

## 🛠️ Troubleshooting

### Container Already Exists

The start script handles this automatically. It will:
1. Start if stopped
2. Attach if running
3. Create if doesn't exist

### Permission Issues

```bash
# Inside container
sudo chown -R appuser:appuser /workspace/code
```

### Rebuild Image

```bash
docker build -t ubuntu-python-dind:latest .
```

### Remove and Start Fresh

```bash
docker rm -f dev-environment
./start-container.sh
```

## 📖 Full Documentation

See `README.md` for complete documentation.

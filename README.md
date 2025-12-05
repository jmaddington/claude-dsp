# Claude Code Development Container

A Docker environment for running Claude Code with `--dangerously-skip-permissions` in a more isolated context. This container provides Ubuntu 24.04 LTS with Python 3.13, Node.js, GCC toolchain, Docker-in-Docker support, and GitHub CLI.

## ⚠️ CRITICAL SECURITY WARNING ⚠️

**This setup does NOT make `--dangerously-skip-permissions` safe.** It's called "dangerously skip" for a reason.

### Understand the Risks

Docker-in-Docker has significant security implications that are NOT minimal:
- Container escape vulnerabilities exist and are discovered regularly
- Privileged mode grants extensive host system access
- Mounted Docker socket provides full Docker daemon control
- A compromised container can potentially compromise the host

### This is ONE Layer of Protection

This container provides **one additional layer of isolation**, but:
- It is NOT a security boundary
- It does NOT eliminate the risks of `--dangerously-skip-permissions`
- It should NOT be relied upon as your only protection
- Claude still has full access to your mounted project directory

### Use at Your Own Risk

By using this setup, you acknowledge:
- You understand the risks of Docker-in-Docker
- You understand the risks of `--dangerously-skip-permissions`
- This is a development convenience, not a security solution
- You are responsible for reviewing all code changes
- **Always commit your work before running Claude**
- **Always review Claude's changes before committing**

## Why This Container?

Despite the warnings above, this container provides benefits:
- **Isolates Claude's access** to only mounted directories (not your entire home directory)
- **Reduces accidental damage** to non-project files
- **Provides a clean development environment** with all common tools
- **Enables parent directory mounting** when cloned into existing projects
- **Makes it easier to destroy and recreate** if something goes wrong

## Features

- **Ubuntu 24.04 LTS** - Latest long-term support release
- **Python 3.13** - Installed from deadsnakes PPA (not built from source)
- **Node.js 23.x** - Latest version with npm
- **GitHub CLI (gh)** - Latest version for GitHub operations
- **GCC Build Chain** - Complete toolchain (gcc, g++, make, cmake, autoconf, automake, etc.)
- **Docker-in-Docker** - Full Docker CE with BuildKit and Compose plugins
- **Claude Code** - AI-powered code assistant
- **Sudo Access** - Passwordless sudo for the `appuser`
- **Parent Directory Mounting** - Automatically mounts parent directory when cloned into projects

## Quick Start

### Option 1: Clone into an existing project (Recommended)

This is the primary use case - clone this repo into your existing project to create an isolated Claude environment:

```bash
# Navigate to your project
cd /path/to/your-project

# Clone this repo into a subdirectory
git clone https://github.com/jmaddington/claude-dsp.git

# Enter the directory and start
cd claude-dsp
./start-container.sh
```

**Important**: The parent directory (`your-project`) will be automatically mounted at `/app` inside the container, giving Claude access to your project files while keeping the rest of your system isolated.

### Option 2: Use with Docker Compose

```bash
# Build and start the container
docker compose up -d

# Attach to the container
docker compose exec ams-dev-environment bash

# Inside the container, run Claude
claude --dangerously-skip-permissions

# Stop the container
docker compose down
```

### Option 3: Build and run manually

```bash
# Build the image
docker build -t ubuntu-python-dind:latest .

# Run the container
docker run -it --privileged \
  --name claude-dev \
  -v /var/run/docker.sock:/var/run/docker.sock \
  -v "$(pwd)/..":/app \
  ubuntu-python-dind:latest
```

## Using Claude Code Safely

### Inside the Container

Once inside the container, you can run Claude Code with full permissions:

```bash
# Navigate to your project (mounted at /app)
cd /app

# Run Claude with skip permissions
claude --dangerously-skip-permissions

# Or use Claude normally (with permission prompts)
claude
```

### Why it's NOT "Safe" - Just "More Isolated"

✅ **Some Benefits**:
- Your host system files outside the mounted directory are less accessible
- Container isolation provides one additional layer
- Easy to destroy and recreate if something goes wrong

❌ **Still VERY Dangerous**:
- **Container escape is possible** - Docker-in-Docker has real security vulnerabilities
- **Privileged mode is powerful** - The container has elevated host access
- **Claude has full access** to files in `/app` (your project directory)
- **Can modify, delete, or create** any files in the mounted directory
- **Can run any commands** inside the container including system commands
- **Has Docker daemon access** - Can control Docker on the host system
- **This is NOT a security boundary** - Do not treat it as one

### Best Practices

1. **Review Claude's actions** - Always check what Claude is doing
2. **Use version control** - Commit your work before running Claude
3. **Limit scope** - Only mount the directories Claude needs
4. **Regular backups** - Keep backups of important work
5. **Destroy and recreate** - If Claude does something unexpected, destroy the container and start fresh

## Directory Structure

```
your-project/               # Your actual project (mounted to /app in container)
├── claude-dsp/            # This repo (cloned into your project)
│   ├── Dockerfile
│   ├── docker-compose.yml
│   ├── start-container.sh
│   └── README.md
├── src/                   # Your project files (accessible at /app/src in container)
├── package.json           # Your project files (accessible at /app/package.json)
└── ...                    # Other project files
```

## Container Mounts

| Host Path | Container Path | Mode | Purpose |
|-----------|---------------|------|---------|
| `../` (parent directory) | `/app` | Read-write | Your project files |
| `/var/run/docker.sock` | `/var/run/docker.sock` | N/A | Docker-in-Docker support |

## Available Tools

All tools are available in the PATH:

```bash
# Python 3.13
python --version

# Node.js and npm
node --version
npm --version

# GitHub CLI
gh --version
gh auth login          # Authenticate with GitHub
gh repo list           # List your repositories
gh issue list          # List issues
gh pr create           # Create pull requests

# GCC toolchain
gcc --version
g++ --version
make --version

# Docker
docker --version
docker compose --version

# Claude Code
claude --version
```

## GitHub CLI Usage

The container includes the latest GitHub CLI. To use it:

```bash
# First time setup - authenticate
gh auth login

# Common operations
gh repo view                           # View current repo
gh issue list                          # List issues
gh issue create --title "Bug" --body "Description"
gh pr create --title "Fix" --body "Details"
gh pr list                            # List pull requests
```

See the [GitHub CLI documentation](https://cli.github.com/manual/) for more commands.

## Docker-in-Docker

You can run Docker commands inside the container:

```bash
# Pull an image
docker pull python:3.13-slim

# Run a container
docker run --rm python:3.13-slim python --version

# Build images
docker build -t myimage .

# Use Docker Compose
docker compose up -d
```

## Security Notes

1. **Container Isolation**: The container only has access to the parent directory (your project). Your home directory and other system files are not accessible.

2. **Privileged Mode**: The container runs in privileged mode to support Docker-in-Docker. This is necessary but means the container has extended privileges.

3. **Sudo Access**: The `appuser` has passwordless sudo inside the container. This is for convenience and doesn't affect host security.

4. **Docker Socket**: The Docker socket is mounted from the host, allowing the container to control the Docker daemon. Be cautious with Docker commands.

5. **Git Credentials**: Your git credentials are NOT automatically available inside the container. Use `gh auth login` or configure git credentials inside the container.

## Customization

### Modifying Mounted Directories

Edit [docker-compose.yml](docker-compose.yml:9):

```yaml
volumes:
  - /var/run/docker.sock:/var/run/docker.sock
  - ../:/app                          # Mounts parent directory
  - /some/other/path:/reference:ro    # Add read-only reference
```

### Adding System Packages

Edit [Dockerfile](Dockerfile:18) and add packages to the `apt-get install` section:

```dockerfile
RUN apt-get update && \
    apt-get install -y --no-install-recommends \
        your-package-here \
        ...
```

### Changing Python Version

The container uses Python 3.13 from the deadsnakes PPA. To change versions, edit [Dockerfile](Dockerfile:59):

```dockerfile
RUN add-apt-repository ppa:deadsnakes/ppa && \
    apt-get update && \
    apt-get install -y --no-install-recommends \
        python3.12 \        # Change version here
        python3.12-venv \
        python3.12-dev \
        ...
```

## Troubleshooting

### Container won't start

```bash
# Check Docker logs
docker logs ams-dev-environment

# Remove and recreate
docker rm -f ams-dev-environment
./start-container.sh
```

### Claude Code not found

```bash
# Check if Claude is in PATH
which claude

# If not, use full path
/home/appuser/.local/bin/claude --version

# Or add to PATH
export PATH="/home/appuser/.local/bin:${PATH}"
```

### Permission issues with project files

```bash
# Inside the container, check ownership
ls -la /app

# Fix ownership if needed (run as root)
sudo chown -R appuser:appuser /app
```

### Docker-in-Docker not working

```bash
# Verify Docker socket is mounted
ls -la /var/run/docker.sock

# Check Docker daemon is accessible
docker info
```

### GitHub CLI authentication

```bash
# If gh auth fails, use a personal access token
gh auth login --with-token < token.txt

# Or use git credentials
git config --global user.name "Your Name"
git config --global user.email "your.email@example.com"
```

## Build Information

- **Base Image**: `ubuntu:24.04`
- **Python**: 3.13 (from deadsnakes PPA)
- **Node.js**: 23.x (from NodeSource)
- **Docker**: Docker CE latest
- **GitHub CLI**: Latest (from official GitHub repository)
- **Claude Code**: Latest (installed via install.sh)

## Development Workflow

Typical workflow when using this container:

1. **Clone into your project**:
   ```bash
   cd your-project
   git clone https://github.com/jmaddington/claude-dsp.git
   cd claude-dsp
   ```

2. **Start the container**:
   ```bash
   ./start-container.sh
   ```

3. **Inside the container, navigate to your project**:
   ```bash
   cd /app  # Your project root
   ```

4. **Run Claude with skip permissions**:
   ```bash
   claude --dangerously-skip-permissions
   ```

5. **Work with Claude** - Let Claude help with your code

6. **Review changes**:
   ```bash
   git status
   git diff
   ```

7. **Commit and push** (using GitHub CLI if desired):
   ```bash
   git add .
   git commit -m "feat: implement feature with Claude assistance [AI]"
   gh pr create
   ```

8. **Exit and stop** when done:
   ```bash
   exit  # Exit container
   docker compose down  # Stop container
   ```

## License

This is a development environment. Please ensure you comply with the licenses of all included software.

## Contributing

Issues and pull requests are welcome! Please see [CONTRIBUTING.md](CONTRIBUTING.md) if available.

## Credits

Created for use with [Claude Code](https://claude.ai/claude-code) by Anthropic.

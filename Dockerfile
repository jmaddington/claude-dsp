# syntax=docker/dockerfile:1
FROM ubuntu:24.04

# Metadata
LABEL maintainer="jonathan@example.com"
LABEL description="Ubuntu 24.04 LTS with Python 3.13, Node.js, GCC toolchain, Docker-in-Docker, GitHub CLI, and Claude Code"

# Set environment variables
ENV DEBIAN_FRONTEND=noninteractive \
    PYTHONUNBUFFERED=1 \
    PYTHONDONTWRITEBYTECODE=1 \
    PIP_NO_CACHE_DIR=1 \
    PIP_DISABLE_PIP_VERSION_CHECK=1 \
    PYTHON_VERSION=3.13 \
    TZ=UTC

# Install system dependencies in a single layer
RUN apt-get update && \
    apt-get install -y --no-install-recommends \
        # Core utilities
        ca-certificates \
        curl \
        wget \
        gnupg \
        lsb-release \
        software-properties-common \
        apt-transport-https \
        sudo \
        # Build essentials and GCC toolchain
        build-essential \
        gcc \
        g++ \
        make \
        cmake \
        pkg-config \
        autoconf \
        automake \
        libtool \
        # Additional tools
        git \
        vim \
        nano \
        unzip && \
    # Clean up apt cache
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*

# Install GitHub CLI (gh)
RUN mkdir -p /etc/apt/keyrings && \
    curl -fsSL https://cli.github.com/packages/githubcli-archive-keyring.gpg -o /etc/apt/keyrings/githubcli-archive-keyring.gpg && \
    chmod go+r /etc/apt/keyrings/githubcli-archive-keyring.gpg && \
    echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/githubcli-archive-keyring.gpg] https://cli.github.com/packages stable main" | \
        tee /etc/apt/sources.list.d/github-cli.list > /dev/null && \
    apt-get update && \
    apt-get install -y gh && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*

# Install Python 3.13 from deadsnakes PPA
RUN add-apt-repository ppa:deadsnakes/ppa && \
    apt-get update && \
    apt-get install -y --no-install-recommends \
        python3.13 \
        python3.13-venv \
        python3.13-dev \
        python3-pip && \
    # Set Python 3.13 as default
    update-alternatives --install /usr/bin/python3 python3 /usr/bin/python3.13 1 && \
    update-alternatives --install /usr/bin/python python /usr/bin/python3.13 1 && \
    # Clean up apt cache
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*

# Install Node.js and npm
RUN curl -fsSL https://deb.nodesource.com/setup_23.x | bash - && \
    apt-get install -y nodejs && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*

# Install Docker Engine for Docker-in-Docker
RUN install -m 0755 -d /etc/apt/keyrings && \
    curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc && \
    chmod a+r /etc/apt/keyrings/docker.asc && \
    echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/ubuntu \
        $(. /etc/os-release && echo "${VERSION_CODENAME}") stable" | \
        tee /etc/apt/sources.list.d/docker.list > /dev/null && \
    apt-get update && \
    apt-get install -y --no-install-recommends \
        docker-ce \
        docker-ce-cli \
        containerd.io \
        docker-buildx-plugin \
        docker-compose-plugin && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*

# Upgrade pip and install common Python packages
RUN pip install --no-cache-dir --upgrade \
    pip \
    setuptools \
    wheel

# Create non-root user with sudo access (no password required)
RUN groupadd -g 1001 appuser && \
    useradd -r -u 1001 -g appuser -s /bin/bash -m appuser && \
    usermod -aG docker appuser && \
    echo "appuser ALL=(ALL) NOPASSWD:ALL" >> /etc/sudoers.d/appuser && \
    chmod 0440 /etc/sudoers.d/appuser

# Install Claude Code as appuser
USER appuser
RUN curl -fsSL https://claude.ai/install.sh | bash -s latest

# Add Claude to PATH for appuser
ENV PATH="/home/appuser/.local/bin:${PATH}"

# Switch back to root for final setup
USER root

# Set working directory
WORKDIR /app

# Change ownership of /app to appuser
RUN chown -R appuser:appuser /app

# Verify installations
RUN echo "=== Installation Verification ===" && \
    python --version && \
    python3 --version && \
    pip --version && \
    gcc --version && \
    g++ --version && \
    make --version && \
    node --version && \
    npm --version && \
    docker --version && \
    gh --version && \
    echo "=== All installations successful ==="

# Switch to appuser for runtime
USER appuser

# Default command
CMD ["/bin/bash"]

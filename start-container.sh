#!/bin/bash

# Start container script for Ubuntu Python DinD development environment
# AIDEV-NOTE: dind-startup; manages privileged container with read-only mounts

set -e

CONTAINER_NAME="dev-environment"
IMAGE_NAME="ubuntu-python-dind:latest"

# Colors for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

echo -e "${GREEN}Starting development container...${NC}"

# Check if container already exists
if docker ps -a --format '{{.Names}}' | grep -q "^${CONTAINER_NAME}$"; then
    echo -e "${YELLOW}Container '${CONTAINER_NAME}' already exists.${NC}"

    # Check if it's running
    if docker ps --format '{{.Names}}' | grep -q "^${CONTAINER_NAME}$"; then
        echo -e "${GREEN}Container is already running. Attaching...${NC}"
        docker exec -it "${CONTAINER_NAME}" /bin/bash
    else
        echo -e "${YELLOW}Starting existing container...${NC}"
        docker start "${CONTAINER_NAME}"
        docker exec -it "${CONTAINER_NAME}" /bin/bash
    fi
else
    echo -e "${GREEN}Creating and starting new container...${NC}"

    docker run -it \
        --name "${CONTAINER_NAME}" \
        --privileged \
        -v /var/run/docker.sock:/var/run/docker.sock \
        -v /Users/jonathanaddington/autotask-data-warehouse:/reference/autotask-data-warehouse:ro \
        -v /Users/jonathanaddington/Dev/IndexOutlookV2:/reference/IndexOutlookV2:ro \
        -v "$(pwd)/code":/workspace/code \
        -v "$(pwd)":/app \
        -e TZ=UTC \
        "${IMAGE_NAME}" \
        /bin/bash
fi

echo -e "${GREEN}Container session ended.${NC}"

#!/bin/bash
set -e

suffix="${1:-docker}"
path=$DOCKER_UBUNTU_NOBLE_PATH
volume="${2:-${path}/ubuntu_volume}"
container_name=ubuntu-noble-container-$suffix
image_name=ubuntu-noble-$suffix


# Check if container exists and manage container lifecycle
if docker ps -a --format '{{.Names}}' | grep -Eq "^ubuntu-noble-container\$"; then
    echo "ubuntu-noble-container container exists."
    
    # Check the container status
    container_state=$(docker inspect --format '{{.State.Status}}' ubuntu-noble-container)
    echo "ubuntu-noble-container container is $container_state"

    if [ "$container_state" = "running" ]; then
        echo " -> Entering the running container"
        docker exec -it ubuntu-noble-container bash
        exit 0
    elif [ "$container_state" = "exited" ]; then
        echo " -> Starting the exited container"
        docker start ubuntu-noble-container
        docker exec -it ubuntu-noble-container bash
        exit 0
    fi
fi

# Start a new container with X11 and volume options
docker run -it --rm \
    --name "ubuntu-noble-container" \
    --volume "$volume:/home/ubuntu_ws/" \
    ubuntu-noble

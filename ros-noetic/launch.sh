#!/bin/bash
set -e

# Path and container configuration
suffix="${1:-docker}"
path=$DOCKER_ROS1_FULL_PATH
volume="${2:-${path}/ros1_volume}"
container_name=ros-noetic-container-$suffix
image_name=ros-noetic-$suffix

# Configuration de X11 pour l'interface graphique (Linux et macOS)
if [[ "$OSTYPE" == "linux-gnu"* ]]; then
    xhost +local:docker
    if [ $? -ne 0 ]; then
        echo "Erreur: impossible de configurer xhost."
        exit 1
    fi
    X11_OPTIONS="--env DISPLAY=$DISPLAY --env QT_X11_NO_MITSHM=1 --volume /tmp/.X11-unix:/tmp/.X11-unix"
elif [[ "$OSTYPE" == "darwin"* ]]; then
    X11_IP=$(ifconfig en0 | grep inet | awk '$1=="inet" {print $2}')
    if [ -z "$X11_IP" ]; then
        echo "Erreur: impossible de déterminer l'IP X11 pour macOS."
        exit 1
    fi
    xhost + $X11_IP
    X11_OPTIONS="--env DISPLAY=${X11_IP:-docker.for.mac.host.internal}:0 -v /tmp/.X11-unix:/tmp/.X11-unix"
else
    echo "Système d'exploitation non pris en charge pour l'affichage X11."
    X11_OPTIONS=""
fi

# Check if container exists and manage container lifecycle
if docker ps -a --format '{{.Names}}' | grep -Eq "^${container_name}\$"; then
    echo "$container_name container exists."
    
    # Check the container status
    container_state=$(docker inspect --format '{{.State.Status}}' $container_name)
    echo "$container_name container is $container_state"

    if [ "$container_state" = "running" ]; then
        echo " -> Entering the running container"
        docker exec -it $container_name bash
        exit 0
    elif [ "$container_state" = "exited" ]; then
        echo " -> Starting the exited container"
        docker start $container_name
        docker exec -it $container_name bash
        exit 0
    fi
fi

# Start a new container with X11 and volume options
docker run -it --rm \
    --name "$container_name" \
    --platform=linux/amd64 \
    $X11_OPTIONS \
    --volume "$volume:/home/dev/catkin_ws/" \
    $image_name

# Revoke X11 access once finished
if [[ "$OSTYPE" == "linux-gnu"* ]]; then
    xhost -local:docker
elif [[ "$OSTYPE" == "darwin"* ]]; then
    xhost - $X11_IP
fi
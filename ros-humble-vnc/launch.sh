#!/bin/sh

suffix="${1:-proto-arm}"
path="$ROS2_SWEB_PA_PATH"   # Must be exported by your environment
volume="${2:-${path}/ros2_volume}"
container_name="ros2-sweb-container$suffix"
image_name="ros2-sweb$suffix"

manage_container() {
    if docker inspect "$container_name" >/dev/null 2>&1; then
        echo "Container $container_name already exists."

        container_state=$(docker inspect --format '{{.State.Status}}' "$container_name")
        echo " -> State: $container_state"

        case "$container_state" in
            running)
                echo " -> Entering the running container"
                docker exec -it "$container_name" bash
                exit 0
                ;;
            exited)
                echo " -> Restarting container"
                docker start "$container_name"
                docker exec -it "$container_name" bash
                exit 0
                ;;
            *)
                echo " -> Removing container in unexpected state ($container_state)"
                docker rm "$container_name"
                ;;
        esac
    fi
}

run_container() {
    docker run \
        --rm \
        -it \
        --privileged \
        --name "$container_name" \
        -v "${volume}:/home/ubuntu/Desktop/ros2_ws" \
        -p 6080:6080 \
        "$image_name:jammy"
}

manage_container
run_container

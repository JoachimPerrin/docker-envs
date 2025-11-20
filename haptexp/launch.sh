suffix="${1:-dev}"
path="$HAPTIC_EXPLORE_PATH"
container_name="container-haptexp-$suffix"
image_name="haptexp-$suffix"

# Function to configure X11 if necessary
setup_x11() {
    if [[ "$OSTYPE" == "linux-gnu"* ]]; then
        if command -v xhost &>/dev/null; then
            xhost +local:docker || { echo "Erreur: impossible de configurer xhost."; exit 1; }
            X11_OPTIONS="--env DISPLAY=$DISPLAY --env QT_X11_NO_MITSHM=1 --volume /tmp/.X11-unix:/tmp/.X11-unix"
        else
            echo "Erreur: xhost n'est pas installé. Installez-le et réessayez."
            exit 1
        fi
    elif [[ "$OSTYPE" == "darwin"* ]]; then
        if command -v ifconfig &>/dev/null; then
            X11_IP=$(ifconfig en0 | grep inet | awk '$1=="inet" {print $2}')
            if [ -z "$X11_IP" ]; then
                echo "Erreur: impossible de déterminer l'IP X11 pour macOS. Vérifiez la connexion réseau."
                exit 1
            fi
            if command -v xhost &>/dev/null; then
                xhost + "$X11_IP" || { echo "Erreur: impossible de configurer xhost."; exit 1; }
            else
                echo "Erreur: xhost n'est pas installé. Installez-le et réessayez."
                exit 1
            fi
            X11_OPTIONS="--env DISPLAY=${X11_IP}:0"
        else
            echo "Erreur: ifconfig n'est pas disponible. Installez-le et réessayez."
            exit 1
        fi
    else
        echo "Système d'exploitation non pris en charge pour l'affichage X11."
        X11_OPTIONS=""
    fi
}

# Function handling the life cycle of the container
manage_container() {
    if docker ps -a --format '{{.Names}}' | grep -Eq "^${container_name}\$"; then
        echo "Le conteneur $container_name existe déjà."

        # Obtenir l'état du conteneur
        container_state=$(docker inspect --format '{{.State.Status}}' "$container_name")
        echo "État du conteneur $container_name : $container_state"

        case "$container_state" in
            running)
                echo " -> Entrée dans le conteneur en cours d'exécution"
                docker exec -it "$container_name" bash
                exit 0
                ;;
            exited)
                echo " -> Redémarrage du conteneur arrêté"
                docker start "$container_name"
                docker exec -it "$container_name" bash
                exit 0
                ;;
            *)
                echo " -> Suppression du conteneur dans un état inattendu ($container_state)"
                docker rm "$container_name"
                ;;
        esac
    fi
}

# Fonction pour lancer un nouveau conteneur
run_container() {
    docker run -it --rm \
        --name "$container_name" \
        --platform=linux/amd64 \
        $X11_OPTIONS \
        -e LIBGL_ALWAYS_SOFTWARE=1 \
        -e XDG_RUNTIME_DIR=/tmp/runtime-${USER} \
        -v "${path}/projet_indus_volume:/home/colcon_ws/project" \
        "$image_name"
}

# Fonction pour révoquer l'accès X11 après la fermeture du conteneur
revoke_x11() {
    if [[ "$OSTYPE" == "linux-gnu"* ]]; then
        xhost -local:docker
    elif [[ "$OSTYPE" == "darwin"* ]]; then
        xhost - "$X11_IP"
    fi
}

# Exécution des fonctions dans l'ordre
setup_x11
manage_container
run_container
revoke_x11

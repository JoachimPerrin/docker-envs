#!/bin/bash
CONTAINER_NAME="ros1-full"
DEFAULT_WS_DIR="/home/dev/catkin_ws"
WS_DIR="${1:-$DEFAULT_WS_DIR}"

echo "Workspace directory défini à : $WS_DIR"

# Source ROS avec le chemin absolu
source "/opt/ros/$ROS_DISTRO/setup.bash" || { echo "Erreur: impossible de sourcer ROS Noetic."; exit 1; }

# Source le setup du workspace si existant, ou créer un workspace si inexistant
if [[ -f "$WS_DIR/devel/setup.bash" ]]; then
    source "$WS_DIR/devel/setup.bash"
    echo "Sourced workspace at $WS_DIR."
elif [[ -d "$WS_DIR/src" ]]; then
    echo "Workspace trouvé à $WS_DIR mais pas encore construit. Exécutez 'catkin_make' pour initialiser."
else
    echo "Répertoire $WS_DIR introuvable. Création d'un nouveau Catkin workspace."
    mkdir -p "$WS_DIR/src"
    echo "Un nouveau workspace a été créé à $WS_DIR. Ajoutez-y des packages et construisez-le avec 'catkin_make'."
fi

# Custom prompt pour distinguer le conteneur
export PS1='🐳  \[\033[1;36m\][${CONTAINER_NAME}] \[\033[1;34m\]\W\[\033[0;35m\] \[\033[1;36m\]# \[\033[0m\]'

# Variables d'environnement pour RViz (rendu logiciel)
export LIBGL_ALWAYS_SOFTWARE=1

# Alias pour la gestion du workspace, avec vérification du répertoire devel
alias build_ws="catkin_make -C $WS_DIR && { [[ -f $WS_DIR/devel/setup.bash ]] && source $WS_DIR/devel/setup.bash; }"

# Ajouter l'alias à .bashrc pour persister entre les sessions
if ! grep -q "alias build_ws" ~/.bashrc; then
    echo "alias build_ws=\"catkin_make -C $WS_DIR && source $WS_DIR/devel/setup.bash\"" >> ~/.bashrc
fi

# Message de bienvenue
echo ""
echo "--- ROS1 ---"
echo "Utilisation du workspace : $WS_DIR"
echo ""

exec "$@"
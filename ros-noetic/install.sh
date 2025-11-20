#!/bin/bash

suffix="${1:-docker}"
ALIAS=ros-noetic-$suffix
DOCKER_ROS1_FULL_PATH="$(pwd)"
LAUNCHER="launch.sh"
BUILDFLAG=""

if [[ "$OSTYPE" == "darwin"* ]]; then
    BUILDFLAG+="--platform=linux/amd64"
fi

# Création de l'image dans docker
docker build $BUILDFLAG --tag ros-noetic-$suffix .

# Fonction d'ajout de l'alias
add_alias() {
    local shell_config=$1
    if [ -f "$shell_config" ]; then
        if ! grep -q "$ALIAS" "$shell_config"; then
            echo "Adding alias $ALIAS to $shell_config"
            {
                echo ""
                echo "# $ALIAS"
                echo "export DOCKER_ROS1_FULL_PATH='$DOCKER_ROS1_FULL_PATH'"
                echo "alias $ALIAS=\"'$DOCKER_ROS1_FULL_PATH/$LAUNCHER' $suffix\""
            } >> "$shell_config"
        fi
    fi
}

# Ajout de l'alias dans le fichier de configuration shell approprié
[ -f ~/.bashrc ] && add_alias ~/.bashrc
[ -f ~/.zshrc ] && add_alias ~/.zshrc

echo "Installation terminée, relancez votre terminal ou executez 'source ~/.bashrc' ou 'source ~/.zshrc' pour activer l'alias '$ALIAS'"

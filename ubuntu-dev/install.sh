##!/bin/bash

docker build --tag ubuntu-noble .

suffix="${1:-docker}"
DOCKER_UBUNTU_NOBLE_PATH="$(pwd)"
ALIAS=ubuntu-noble
LAUNCHER="launch.sh"

add_alias() {
    local shell_config=$1
    if [ -f "$shell_config" ]; then
        if ! grep -q "$ALIAS" "$shell_config"; then
            echo "Adding alias $ALIAS to $shell_config"
            {
                echo ""
                echo "# $ALIAS"
                echo "export DOCKER_UBUNTU_NOBLE_PATH='$DOCKER_UBUNTU_NOBLE_PATH'"
                echo "alias $ALIAS=\"'$DOCKER_UBUNTU_NOBLE_PATH/$LAUNCHER' $suffix\""
            } >> "$shell_config"
        fi
    fi
}

[ -f ~/.bashrc ] && add_alias ~/.bashrc
[ -f ~/.zshrc ] && add_alias ~/.zshrc

echo "Installation terminée, relancez votre terminal ou executez 'source ~/.bashrc' ou 'source ~/.zshrc' pour activer l'alias '$ALIAS'"

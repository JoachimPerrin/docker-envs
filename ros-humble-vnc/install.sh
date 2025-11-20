#!/bin/sh

# This script eases the Docker image build; run it from the repo root.
suffix="${1:-docker}"
ALIAS="ros2-sweb-$suffix"
ROS2_SWEB_PA_PATH="$(pwd)"
LAUNCHER="launch.sh"
BUILDFLAG=""

echo "Creating the Docker image ros2-sweb-$suffix ..."

docker build $BUILDFLAG \
  --tag "ros2-sweb-$suffix:jammy" \
  --build-arg BASE_TAG=jammy .

add_alias() {
    shell_config="$1"

    if ! grep -q "alias $ALIAS=" "$shell_config" 2>/dev/null; then
        echo "Adding alias $ALIAS to $shell_config ..."
        {
            echo ""
            echo "# Alias to launch the ros2-sweb-$suffix environment"
            echo "export ROS2_SWEB_PA_PATH=\"$ROS2_SWEB_PA_PATH\""
            echo "alias $ALIAS=\"$ROS2_SWEB_PA_PATH/$LAUNCHER -$suffix\""
        } >> "$shell_config"
        echo "Alias added in $shell_config."
    else
        echo "Alias $ALIAS already exists in $shell_config."
    fi
}

# Add alias to available shell configs
[ -f "$HOME/.bashrc" ] && add_alias "$HOME/.bashrc"
[ -f "$HOME/.zshrc" ] && add_alias "$HOME/.zshrc"

echo "Installation completed."
echo "Run 'source ~/.bashrc' or 'source ~/.zshrc' to activate the alias '$ALIAS'."

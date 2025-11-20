suffix="${1:-docker}"
ALIAS=haptic-explore-$suffix
HAPTIC_EXPLORE_PATH=$(pwd)
RUNNER=runner.sh
BUILDFLAG=""

if [[ "$OSTYPE" == "darwin"* ]]; then
    BUILDFLAG+="--platform=linux/amd64"
fi

# Create the image using the given suffix
echo "Creating the docker image haptexp-$suffix ..."
docker build $BUILDFLAG --tag haptexp-$suffix .devcontainer

# Function adding the alias formulae to the shell file
add_alias() {
    local shell_config=$1
    if ! grep -q "alias $ALIAS" "$shell_config"; then
        echo "Adding the alias $ALIAS in $shell_config ..."
        {
            echo ""
            echo "# Alias to launch the haptexp-$suffix environnement"
            echo "export HAPTIC_EXPLORE_PATH='$HAPTIC_EXPLORE_PATH'"
            echo "alias $ALIAS=\"$HAPTIC_EXPLORE_PATH/$BUILDER $suffix\""
        } >> "$shell_config"
        echo "Alias added in $shell_config."
    else
        echo "Alias $ALIAS already in $shell_config."
    fi
}

# Try to add the alias to ~/.bashrc or ~/.zshrc
[ -f ~/.bashrc ] && add_alias ~/.bashrc
[ -f ~/.zshrc ] && add_alias ~/.zshrc

echo "Installation completed."
echo "Run 'source ~/.bashrc' or 'source ~/.zshrc' to activate the alias '$ALIAS'."
#!/bin/sh

# This scirpt is meant to setup a new terminal within the container
echo "sourcing ros humble ..."
source /opt/ros/humble/setup.bash
if [[ -f "$WORKDIR/install/setup.bash" ]]; then
    source "$WORKDIR/install/setup.bash"
    echo "sourcing project ..."
fi

# personalized console prompt
export PS1='🐳🐢  \[\033[1;36m\][ros-humble-vnc] \[\033[1;34m\]\W\[\033[0;35m\] \[\033[1;36m\]# \[\033[0m\]'

# Domain to use (avoid overlapping with nodes on same network), chose between 0 and 101 inclusive
export ROS_DOMAIN_ID=57

# workspace sourcing alias
alias sws="source $WORKDIR/install/setup.bash "
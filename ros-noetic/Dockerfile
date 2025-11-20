# Base ROS Noetic desktop full
FROM osrf/ros:noetic-desktop-full

ARG USERNAME=dev

# Install dependencies
RUN apt-get update && \
    apt-get install -y --no-install-recommends \
    libx11-dev libxcb1 libxext6 libxrender1 libxi6 libxrandr2 \
    mesa-utils libgl1-mesa-glx libgl1-mesa-dri x11-apps \
    libfreetype6 libfontconfig1 build-essential cmake git \
    libpoco-dev libeigen3-dev net-tools nano wget tree \
    qtbase5-dev python3-pip python3-rosdep && \
    rm -rf /var/lib/apt/lists/* && \
    apt-get clean

# Python tools
RUN python3 -m pip install --no-cache-dir --upgrade pip && \
    python3 -m pip install --no-cache-dir click

# rosdep: the image already has the default sources file → do NOT run `rosdep init`
RUN rosdep update

# Create non-root user
RUN groupadd -r $USERNAME && \
    useradd -m -g $USERNAME -G sudo $USERNAME && \
    echo "$USERNAME ALL=(ALL) NOPASSWD:ALL" >> /etc/sudoers

# Prepare workspace
WORKDIR /home/$USERNAME/catkin_ws
RUN mkdir -p src && \
    chown -R $USERNAME:$USERNAME /home/$USERNAME

# Add setup script
COPY setup.sh /noetic_setup.sh
RUN chmod +x /noetic_setup.sh && \
    echo 'if [ -f /noetic_setup.sh ]; then source /noetic_setup.sh; fi' >> /home/$USERNAME/.bashrc && \
    chown $USERNAME:$USERNAME /home/$USERNAME/.bashrc

# Switch to non-root
USER $USERNAME
CMD ["bash"]

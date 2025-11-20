# From existing image with vnc for ubuntu 22.04 on amd64 (not arm64 because OpenHaptic libs target amd64)
FROM atsushisaito/docker-ubuntu-sweb:22.04@sha256:5be6d40f5f538428126aa2cb2b3dc04248fd27f6f0b6f5ce09684868a544e7d3

# Install dependencies TODO: check if all are necessary
RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential g++ \
    cmake \
    nano \
    libgl1-mesa-dev \
    libglu1-mesa-dev \
    libxi-dev \
    libxmu-dev \
    libxext-dev \
    libmotif-dev \
    libncurses5 \
    libtinfo5 \
    libncurses5-dev \
    freeglut3-dev \
    libfreetype6-dev \
    unzip \
    x11-apps && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*

# Download OpenHaptics
RUN wget --no-check-certificate https://s3.amazonaws.com/dl.3dsystems.com/binaries/support/downloads/KB+Files/Open+Haptics/openhaptics_3.4-0-developer-edition-amd64.tar.gz && \
    tar -xzf openhaptics_3.4-0-developer-edition-amd64.tar.gz && \
    rm openhaptics_3.4-0-developer-edition-amd64.tar.gz

# Download Driver for Touch haptic device
RUN wget --no-check-certificate https://s3.us-east-1.amazonaws.com/dl.3dsystems.com/binaries/Sensable/Linux/TouchDriver_2024_09_19.tgz && \
    tar -xzf TouchDriver_2024_09_19.tgz && \
    rm TouchDriver_2024_09_19.tgz

# Run the installation script for OpenHaptic SDK
RUN chmod +x /openhaptics_3.4-0-developer-edition-amd64/install && \
    echo "y\nq" | /openhaptics_3.4-0-developer-edition-amd64/install

# /TouchDriver_2024_09_19/install_haptic_driver && \
RUN chmod +x /TouchDriver_2024_09_19/install_haptic_driver && \
    cp -r /TouchDriver_2024_09_19/bin/* /usr/bin && \
    cp -r /TouchDriver_2024_09_19/usr/lib/* /usr/lib
# --device=/dev/bus/usb -v /dev/bus/usb:/dev/bus/usb
RUN echo "export PS1='🐳 \[\033[1;36m\][haptic-exploration] \[\033[1;34m\]\W\[\033[0;35m\] \[\033[1;36m\]# \[\033[0m\]'" >> ~/.bashrc

# Create a work directory on the Desktop and clone the git repo into it

RUN mkdir -p /home/ubuntu/Desktop/Haptic-Exploration
WORKDIR /home/ubuntu/Desktop/Haptic-Exploration
# RUN git clone https://github.com/Neuro-Robotic-Touch-Laboratory/Haptic-Exploration.git .

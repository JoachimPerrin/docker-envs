# Ubuntu Jammy (22.04, LTS and compatible with ROS2 humble), arm64 target
FROM atsushisaito/docker-ubuntu-sweb:22.04@sha256:7cce248e79e1ada83ce3232d8754b89ae4f6b25de6fa4b16d339f3ca8c96ec5d

ENV DEBIAN_FRONTEND=noninteractive
ENV LANG=en_US.UTF-8
ENV LC_ALL=en_US.UTF-8

# Install basic deps + locales
RUN apt-get update && apt-get install -y --no-install-recommends \
    locales \
    curl \
    gnupg2 \
    lsb-release \
    software-properties-common \
    && locale-gen en_US.UTF-8 \
    && update-locale LC_ALL=en_US.UTF-8 LANG=en_US.UTF-UTF-8

# Enable universe repo
RUN add-apt-repository universe

# Add ROS2 apt repo (ARM64 compatible)
RUN set -e; \
    ROS_APT_SOURCE_VERSION=$(curl -s https://api.github.com/repos/ros-infrastructure/ros-apt-source/releases/latest \
    | grep -F "tag_name" | awk -F\" '{print $4}'); \
    curl -L -o /tmp/ros2-apt-source.deb \
    "https://github.com/ros-infrastructure/ros-apt-source/releases/download/${ROS_APT_SOURCE_VERSION}/ros2-apt-source_${ROS_APT_SOURCE_VERSION}.$(. /etc/os-release && echo $VERSION_CODENAME)_all.deb"; \
    dpkg -i /tmp/ros2-apt-source.deb

# Update and upgrade
RUN apt-get update && apt-get upgrade -y

# Install ROS2 Humble desktop
RUN apt-get install -y \
    ros-humble-desktop \
    ros-dev-tools \
    && rm -rf /var/lib/apt/lists/*

RUN echo "export PS1='🐳 \[\033[1;36m\][haptic-exploration] \[\033[1;34m\]\W\[\033[0;35m\] \[\033[1;36m\]# \[\033[0m\]'" >> ~/.bashrc
RUN echo "source /opt/ros/humbleLsetup.bash" >> ~/.bashrc
RUN mkdir -p /home/ubuntu/Desktop/ros2_ws
WORKDIR /home/ubuntu/Desktop/ros2_ws 
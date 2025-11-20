FROM atsushisaito/docker-ubuntu-sweb-ros:humble-desktop@sha256:3ad1a14382301805cd6765a3f079b72c7afa3e42568a713ad7db5b68a9fb1fea

RUN apt-get update && apt-get install -y --no-install-recommends \
    python3-colcon-common-extensions \
    && rm -rf /var/lib/apt/lists/* \
    && apt-get clean

RUN echo "export PS1='🐳 \[\033[1;36m\][haptic-exploration] \[\033[1;34m\]\W\[\033[0;35m\] \[\033[1;36m\]# \[\033[0m\]'" >> ~/.bashrc
RUN echo "source /opt/ros/humbleLsetup.bash" >> ~/.bashrc

RUN mkdir -p /home/ubuntu/Desktop/ros2_ws
WORKDIR /home/ubuntu/Desktop/ros2_ws 

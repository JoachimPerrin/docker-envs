FROM ubuntu:noble-20241015@sha256:278628f08d4979fb9af9ead44277dbc9c92c2465922310916ad0c46ec9999295

RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential \
    valgrind \
    gcc \
    g++ \
    gdb \
    vim \
    git \
    nano && \
    rm -rf /var/lib/apt/lists/* && apt-get clean

WORKDIR /home/$USERNAME/ubuntu_ws
COPY setup.sh /ubuntu_setup.sh

ARG USERNAME=dev
RUN groupadd -r $USERNAME && \
    useradd -m -g $USERNAME -G sudo $USERNAME && \
    echo "$USERNAME ALL=(ALL) NOPASSWD:ALL" >> /etc/sudoers && \
    mkdir -p /home/ubuntu_ws/src && \
    chown -R $USERNAME:$USERNAME /home && \
    chmod +x /ubuntu_setup.sh && \
    echo 'if [ -f /ubuntu_setup.sh ]; then source /ubuntu_setup.sh; fi' >> "/home/$USERNAME/.bashrc"

USER $USERNAME
CMD ["bash"]

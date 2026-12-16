FROM jenkins/inbound-agent:latest

USER root

RUN apt-get update && apt-get install -y \
    git \
    curl \
    build-essential \
    debhelper \
    devscripts \
    fakeroot \
    sudo \
    && rm -rf /var/lib/apt/lists/*

RUN echo 'jenkins ALL=(root) NOPASSWD: /usr/bin/dpkg' \
    > /etc/sudoers.d/jenkins-packages && \
    chmod 0440 /etc/sudoers.d/jenkins-packages

USER jenkins

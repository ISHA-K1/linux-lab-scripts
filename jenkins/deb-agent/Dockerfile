FROM jenkins/inbound-agent:latest

USER root

RUN apt-get update && apt-get install -y \
    git \
    curl \
    build-essential \
    debhelper \
    devscripts \
    fakeroot \
    && rm -rf /var/lib/apt/lists/*

USER jenkins

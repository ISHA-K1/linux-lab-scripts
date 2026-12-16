FROM jenkins/inbound-agent:latest

USER root

RUN apt-get update && apt-get install -y \
    git \
    curl \
    build-essential \
    rpm \
    debhelper \
    devscripts \
    fakeroot \
    tar \
    gzip \
    shellcheck \
    gh

USER jenkins

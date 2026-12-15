FROM jenkins/inbound-agent:latest

USER root

RUN apt-get update && apt-get install -y \
    git \
    curl \
    rpm \
    tar \
    gzip \
    && rm -rf /var/lib/apt/lists/*

USER jenkins

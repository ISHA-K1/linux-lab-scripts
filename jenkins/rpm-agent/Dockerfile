FROM jenkins/inbound-agent:latest AS inbound

FROM fedora:43

USER root

RUN dnf install -y \
    java-21-openjdk-headless \
    git \
    curl \
    rpm-build \
    rpmdevtools \
    tar \
    gzip \
    sudo \
    findutils \
    coreutils \
    gawk \
    shadow-utils \
    && dnf clean all

RUN groupadd -g 1000 jenkins && \
    useradd -m -u 1000 -g 1000 -s /bin/bash jenkins

COPY --from=inbound /usr/share/jenkins/agent.jar /usr/share/jenkins/agent.jar
COPY --from=inbound /usr/local/bin/jenkins-agent /usr/local/bin/jenkins-agent

RUN mkdir -p /home/jenkins/agent && \
    chown -R jenkins:jenkins /home/jenkins

ENV HOME=/home/jenkins

RUN echo 'jenkins ALL=(root) NOPASSWD: /usr/bin/rpm' \
    > /etc/sudoers.d/jenkins-packages && \
    chmod 0440 /etc/sudoers.d/jenkins-packages

USER jenkins

WORKDIR /home/jenkins

ENTRYPOINT ["/usr/local/bin/jenkins-agent"]

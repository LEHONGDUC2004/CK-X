# Base Image
FROM ubuntu:22.04

# Switch to root user for installations
USER 0

# Update and install required dependencies
RUN apt-get update && apt-get install -y \
    curl \
    wget \
    apt-transport-https \
    ca-certificates \
    gnupg \
    lsb-release \
    software-properties-common \
    openssh-server \
    vim \
    bash-completion\
    nano \
    docker.io\
    docker-compose-v2\
    jq

# `docker compose` plugin, also callable as the classic `docker-compose`
RUN ln -s /usr/libexec/docker/cli-plugins/docker-compose /usr/local/bin/docker-compose

# Accept build-time architecture argument
ARG TARGETARCH

# kubectl, pinned to the Kubernetes minor version of the exam and of the lab clusters
ARG KUBECTL_VERSION=v1.37.3
RUN curl -fsSLo /usr/local/bin/kubectl "https://dl.k8s.io/release/${KUBECTL_VERSION}/bin/linux/${TARGETARCH}/kubectl" \
    && chmod +x /usr/local/bin/kubectl && kubectl version --client

# Install Helm
RUN curl -fsSL -o get_helm.sh https://raw.githubusercontent.com/helm/helm/main/scripts/get-helm-3 \
    && chmod 700 get_helm.sh \
    && ./get_helm.sh \
    && rm get_helm.sh

#override docker daemon to use cfg2group
#use cgroupfs driver, and force the classic image store with the vfs storage
#driver so `docker build`/pull work inside this nested (docker-in-docker)
#jumphost — the containerd overlayfs snapshotter cannot mount overlay-on-overlay
#here ("failed to mount ... overlay ... invalid argument").
# registry-mirrors: Docker Hub pulls go through the compose registry-cache (falls back to Docker Hub)
RUN echo '{ "exec-opts": ["native.cgroupdriver=cgroupfs"], "storage-driver": "vfs", "features": { "containerd-snapshotter": false }, "registry-mirrors": ["http://registry-cache:5000"], "insecure-registries": ["registry-cache:5000"] }' > /etc/docker/daemon.json

# Set up SSH server
RUN mkdir -p /var/run/sshd

# Generate SSH host keys
RUN ssh-keygen -A

# Disable SSH authentication (VERY INSECURE: USE WITH CAUTION)
RUN sed -i 's/#PermitRootLogin prohibit-password/PermitRootLogin yes/' /etc/ssh/sshd_config
RUN sed -i 's/#PasswordAuthentication yes/PasswordAuthentication yes/' /etc/ssh/sshd_config
RUN sed -i 's/#PermitEmptyPasswords no/PermitEmptyPasswords yes/' /etc/ssh/sshd_config
RUN sed -i 's/#PubkeyAuthentication yes/PubkeyAuthentication no/' /etc/ssh/sshd_config
RUN sed -i 's/#UsePAM yes/UsePAM no/' /etc/ssh/sshd_config

# Completely remove password requirement
RUN echo "root::0:0:root:/root:/bin/bash" > /etc/passwd

# Create a new user 'candidate' with Docker permissions
RUN useradd -m candidate

#disable password login for candidate user
RUN echo "candidate::0:0:candidate:/home/candidate:/bin/bash" > /etc/passwd
RUN echo "candidate:x:1000:1000:candidate:/home/candidate:/bin/bash" >> /etc/passwd

# Set up Minikube cluster on startup
RUN mkdir -p /home/candidate/.kube /home/candidate/.minikube
RUN chown -R candidate: /home/candidate/.kube /home/candidate/.minikube

# Supply-chain tools used by the CKS labs (same tools the real exam provides)
ARG TRIVY_VERSION=v0.76.2
ARG BOM_VERSION=v0.8.0
RUN curl -sfL https://raw.githubusercontent.com/aquasecurity/trivy/${TRIVY_VERSION}/contrib/install.sh | sh -s -- -b /usr/local/bin ${TRIVY_VERSION} \
    && curl -fsSLo /usr/local/bin/bom "https://github.com/kubernetes-sigs/bom/releases/download/${BOM_VERSION}/bom-${TARGETARCH}-linux" \
    && chmod +x /usr/local/bin/bom \
    && trivy --version >/dev/null && bom version >/dev/null

# Static analysis, YAML and service-mesh tools used by the CKS labs (cks-001..006)
ARG KUBESEC_VERSION=v2.15.0
ARG KUBE_LINTER_VERSION=v0.8.3
ARG YQ_VERSION=v4.54.3
ARG ISTIO_VERSION=1.32.0
RUN gh=https://github.com \
    && curl -fsSL "$gh/controlplaneio/kubesec/releases/download/${KUBESEC_VERSION}/kubesec_linux_${TARGETARCH}.tar.gz" | tar -xz -C /usr/local/bin kubesec \
    && kl=kube-linter-linux; [ "$TARGETARCH" = arm64 ] && kl=kube-linter-linux_arm64; \
    curl -fsSLo /usr/local/bin/kube-linter "$gh/stackrox/kube-linter/releases/download/${KUBE_LINTER_VERSION}/$kl" \
    && curl -fsSLo /usr/local/bin/yq "$gh/mikefarah/yq/releases/download/${YQ_VERSION}/yq_linux_${TARGETARCH}" \
    && curl -fsSL "$gh/istio/istio/releases/download/${ISTIO_VERSION}/istioctl-${ISTIO_VERSION}-linux-${TARGETARCH}.tar.gz" | tar -xz -C /usr/local/bin istioctl \
    && chmod +x /usr/local/bin/kubesec /usr/local/bin/kube-linter /usr/local/bin/yq /usr/local/bin/istioctl \
    && kubesec version >/dev/null && kube-linter version >/dev/null && yq --version >/dev/null && istioctl version --remote=false >/dev/null

# The scripts come after the big downloads: changing one does not download the tools again
# Copy exam environment scripts
COPY scripts/prepare-exam-env.sh /usr/local/bin/prepare-exam-env
COPY scripts/cleanup-exam-env.sh /usr/local/bin/cleanup-exam-env
COPY scripts/start.sh /usr/local/bin/jumphost-start

# Make scripts executable
# Strip Windows CRLF line endings (checkouts on Windows) so the scripts run in Linux
RUN sed -i 's/\r$//' /usr/local/bin/prepare-exam-env /usr/local/bin/cleanup-exam-env /usr/local/bin/jumphost-start
RUN chmod +x /usr/local/bin/prepare-exam-env
RUN chmod +x /usr/local/bin/cleanup-exam-env
RUN chmod +x /usr/local/bin/jumphost-start

RUN mkdir -p /tmp/exam-env

# Node access for kind-based CKA/CKS labs: `ssh <node>` opens a root shell on a
# cluster node, `node-exec` runs commands there (setup/validation scripts).
COPY scripts/ck-ssh.sh /usr/local/bin/ssh
COPY scripts/node-exec.sh /usr/local/bin/node-exec
RUN sed -i 's/\r$//' /usr/local/bin/ssh /usr/local/bin/node-exec && chmod +x /usr/local/bin/ssh /usr/local/bin/node-exec

# Saves the session (clusters, history, files) to ./exam-reports before cleanup
COPY scripts/collect-exam-report.sh /usr/local/bin/collect-exam-report
RUN sed -i 's/\r$//' /usr/local/bin/collect-exam-report && chmod +x /usr/local/bin/collect-exam-report

# Expose SSH port
EXPOSE 22

RUN echo "export TERM=xterm" >> /home/candidate/.bashrc
# Default KUBECONFIG to this host's own cluster for multi-cluster exams:
# the facilitator writes /home/candidate/.exam-cluster with the cluster name,
# and this host uses kubeconfig-<cluster> (a single, already-selected context).
# When no marker is present (single-cluster labs) it uses the shared kubeconfig.
RUN printf '%s\n' \
    '__ck_marker=/home/candidate/.exam-cluster' \
    'if [ -r "$__ck_marker" ]; then __ck_cluster="$(cat "$__ck_marker" 2>/dev/null)"; fi' \
    'if [ -n "$__ck_cluster" ] && [ -f "/home/candidate/.kube/kubeconfig-$__ck_cluster" ]; then' \
    '  export KUBECONFIG="/home/candidate/.kube/kubeconfig-$__ck_cluster"' \
    'else' \
    '  export KUBECONFIG=/home/candidate/.kube/kubeconfig' \
    'fi' \
    'unset __ck_marker __ck_cluster' \
    >> /home/candidate/.bashrc
RUN echo "PS1='\[\e[32m\]\u@\h:\w\$ \[\e[0m\]'" >> /home/candidate/.bashrc

#set kubectl autocompletion
RUN echo "source /usr/share/bash-completion/bash_completion" >> /home/candidate/.bashrc && \
    echo "source <(kubectl completion bash)" >> /home/candidate/.bashrc && \
    echo "alias k=kubectl" >> /home/candidate/.bashrc && \
    echo "complete -F __start_kubectl k" >> /home/candidate/.bashrc && \
    echo "source <(helm completion bash)" >> /home/candidate/.bashrc

# Write every command to ~/.bash_history at once, with its time, so the exam
# report has the full timeline even while terminals are still open.
RUN printf '%s\n' \
    'export HISTTIMEFORMAT="%F %T " HISTSIZE=100000 HISTFILESIZE=100000 HISTCONTROL=ignorespace' \
    'shopt -s histappend' \
    'PROMPT_COMMAND="history -a${PROMPT_COMMAND:+; $PROMPT_COMMAND}"' \
    >> /home/candidate/.bashrc

#start ssh service
RUN useradd -r -s /usr/sbin/nologin sshd
# RUN service ssh start

ENV CLUSTER_NAME=cluster

# Start SSH and the nested Docker daemon (also after a container restart)
CMD ["/usr/local/bin/jumphost-start"]

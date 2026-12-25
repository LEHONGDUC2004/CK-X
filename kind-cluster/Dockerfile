FROM docker:dind

# Accept build-time architecture argument
ARG TARGETARCH

#install curl
RUN apk add --no-cache curl
# use our own to start kind cluster
COPY entrypoint.sh /usr/local/bin/entrypoint.sh
# Strip Windows CRLF line endings (checkouts on Windows) so the scripts run in Linux
RUN sed -i 's/\r$//' /usr/local/bin/entrypoint.sh && chmod +x /usr/local/bin/entrypoint.sh

# persist existing entrypoint
RUN cp /usr/local/bin/dockerd-entrypoint.sh /usr/local/bin/startup.sh

#copy scripts
COPY scripts/ /usr/local/bin/

#make scripts executable
RUN sed -i 's/\r$//' /usr/local/bin/env-setup /usr/local/bin/env-cleanup /usr/local/bin/k3d-install.sh /usr/local/bin/kind-setup
RUN chmod +x /usr/local/bin/env-setup
RUN chmod +x /usr/local/bin/env-cleanup
RUN chmod +x /usr/local/bin/k3d-install.sh
RUN chmod +x /usr/local/bin/kind-setup

ENV KIND_DEFAULT_VERSION=v1.32.3

# kind (kubeadm-based clusters) for labs that need real control-plane internals:
# static pods, etcd, kubelet as a systemd service, kubeadm upgrade, audit logs...
# Labs opt in per cluster with "provider": "kind" in their config.json.
ARG KIND_VERSION=v0.33.0
RUN curl -fsSLo /usr/local/bin/kind "https://github.com/kubernetes-sigs/kind/releases/download/${KIND_VERSION}/kind-linux-${TARGETARCH:-amd64}" \
    && chmod +x /usr/local/bin/kind

# Add-ons for kind clusters created with CNI profile "ckad" (see kind-setup): fetched at
# build time so a lab start does not depend on GitHub. ingress-nginx is the bare-metal
# variant (NodePort Service), metrics-server is patched for kind's self-signed kubelet certs.
ARG INGRESS_NGINX_VERSION=controller-v1.15.1
ARG METRICS_SERVER_VERSION=v0.9.1
RUN mkdir -p /opt/ckx-addons \
    && curl -fsSLo /opt/ckx-addons/ingress-nginx.yaml "https://raw.githubusercontent.com/kubernetes/ingress-nginx/${INGRESS_NGINX_VERSION}/deploy/static/provider/baremetal/deploy.yaml" \
    && curl -fsSLo /opt/ckx-addons/metrics-server.yaml "https://github.com/kubernetes-sigs/metrics-server/releases/download/${METRICS_SERVER_VERSION}/components.yaml"

# etcdctl/etcdutl for the control-plane nodes, and k3d for the single-server labs: baked in,
# so neither a container start nor a lab start downloads them.
ARG ETCD_VERSION=v3.6.6
RUN curl -fsSL "https://github.com/etcd-io/etcd/releases/download/${ETCD_VERSION}/etcd-${ETCD_VERSION}-linux-${TARGETARCH:-amd64}.tar.gz" \
      | tar -xz -C /opt/ckx-addons --strip-components=1 "etcd-${ETCD_VERSION}-linux-${TARGETARCH:-amd64}/etcdctl" "etcd-${ETCD_VERSION}-linux-${TARGETARCH:-amd64}/etcdutl"

RUN apk add --no-cache openssh-server
RUN apk add bash
RUN TAG=v5.8.3 bash /usr/local/bin/k3d-install.sh && k3d version
RUN apk add openssh-server-pam

RUN ssh-keygen -A

# allow root ssh login without password 
RUN sed -i 's/#PermitRootLogin prohibit-password/PermitRootLogin yes/' /etc/ssh/sshd_config
RUN sed -i 's/#PasswordAuthentication yes/PasswordAuthentication yes/' /etc/ssh/sshd_config
RUN sed -i 's/#PermitEmptyPasswords no/PermitEmptyPasswords yes/' /etc/ssh/sshd_config
RUN sed -i 's/#PubkeyAuthentication yes/PubkeyAuthentication no/' /etc/ssh/sshd_config
RUN sed -i 's/^#UsePAM yes/UsePAM no/' /etc/ssh/sshd_config

# create a non-login user for ssh access
RUN adduser -D -s /bin/bash candidate
RUN passwd -d candidate

# #set not password for candidate user
RUN echo "candidate::0:0:candidate:/home/candidate:/bin/bash" > /etc/passwd
RUN echo "candidate:x:1000:1000:candidate:/home/candidate:/bin/bash" >> /etc/passwd

# create a home directory for the candidate user
RUN mkdir -p /home/candidate
RUN chown -R candidate: /home/candidate

EXPOSE 6443
ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
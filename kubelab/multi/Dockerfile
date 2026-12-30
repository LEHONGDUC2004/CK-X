FROM kindest/node:v1.37.0@sha256:a1ed56cfb0e7b93589bdf97c8cd566405a265939e3620fc4f5de89adff580ae5
RUN mkdir -p /opt/cka && mv /usr/bin/kubeadm /usr/bin/kubelet /usr/bin/kubectl /opt/cka/ && cd /opt/cka && sha256sum kubeadm kubelet kubectl > SHA256SUMS && systemctl disable kubelet && sed 's/{{ .PodSubnet }}/10.244.0.0\/16/g' /kind/manifests/default-cni.yaml > kindnet.yaml
COPY bashrc /opt/cka/bashrc
COPY start /opt/cka/start
RUN chmod 755 /opt/cka/start
ENTRYPOINT ["/opt/cka/start"]

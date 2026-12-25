#!/bin/bash
# Q10: cluster2-worker runs kubelet/kubeadm 1.36.7 from the v1.36 apt repo (packages on hold); the control plane is v1.37.0.
kubectl uncordon cluster2-worker >/dev/null 2>&1
node-exec cluster2-worker <<'NODE' || exit 1
export DEBIAN_FRONTEND=noninteractive
mkdir -p /etc/apt/keyrings
# the keyring holds the keys of both repositories, so only the repository URL has to be changed
for v in 1.36 1.37; do curl -fsSL https://pkgs.k8s.io/core:/stable:/v$v/deb/Release.key | gpg --dearmor --yes -o /tmp/k$v.gpg || exit 1; done
cat /tmp/k1.36.gpg /tmp/k1.37.gpg > /etc/apt/keyrings/kubernetes-apt-keyring.gpg
echo "deb [signed-by=/etc/apt/keyrings/kubernetes-apt-keyring.gpg] https://pkgs.k8s.io/core:/stable:/v1.36/deb/ /" > /etc/apt/sources.list.d/kubernetes.list
apt-mark unhold kubelet kubeadm >/dev/null 2>&1
for i in 1 2 3; do
  apt-get update -qq </dev/null >/dev/null 2>&1 && \
  apt-get install -y -qq --allow-downgrades -o Dpkg::Options::=--force-confold kubelet=1.36.7-1.1 kubeadm=1.36.7-1.1 </dev/null >/dev/null 2>&1 && break
  sleep 5
done
apt-mark hold kubelet kubeadm </dev/null >/dev/null
systemctl daemon-reload && systemctl restart kubelet
kubelet --version | grep -qx 'Kubernetes v1.36.7'
NODE
for _ in $(seq 1 40); do
    [[ $(kubectl get node cluster2-worker -o jsonpath='{.status.nodeInfo.kubeletVersion} {.status.conditions[?(@.type=="Ready")].status}' 2>/dev/null) == "v1.36.7 True" ]] && exit 0
    sleep 3
done
exit 1

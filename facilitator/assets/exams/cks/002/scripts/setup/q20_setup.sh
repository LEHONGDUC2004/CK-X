#!/bin/bash
# Q20: cluster3-worker runs kubelet/kubeadm 1.36.7 from the v1.36 apt repo (packages on hold); control plane is v1.37.0
kubectl uncordon cluster3-worker >/dev/null 2>&1
node-exec cluster3-worker <<'EOF' || exit 1
export DEBIAN_FRONTEND=noninteractive
mkdir -p /etc/apt/keyrings /var/lib/ckx
rm -f /var/lib/ckx/q20-downgraded
# keyring holds the v1.36 and the v1.37 repository keys, so the candidate only has to change the repo URL
curl -fsSL https://pkgs.k8s.io/core:/stable:/v1.36/deb/Release.key | gpg --dearmor --yes -o /tmp/k136.gpg
curl -fsSL https://pkgs.k8s.io/core:/stable:/v1.37/deb/Release.key | gpg --dearmor --yes -o /tmp/k137.gpg
cat /tmp/k136.gpg /tmp/k137.gpg > /etc/apt/keyrings/kubernetes-apt-keyring.gpg
echo "deb [signed-by=/etc/apt/keyrings/kubernetes-apt-keyring.gpg] https://pkgs.k8s.io/core:/stable:/v1.36/deb/ /" > /etc/apt/sources.list.d/kubernetes.list
apt-mark unhold kubelet kubeadm >/dev/null 2>&1
for i in 1 2 3; do
  apt-get update -qq </dev/null >/dev/null 2>&1 && \
  apt-get install -y -qq --allow-downgrades -o Dpkg::Options::=--force-confold kubelet=1.36.7-1.1 kubeadm=1.36.7-1.1 </dev/null >/dev/null 2>&1 && break
  sleep 5
done
apt-mark hold kubelet kubeadm </dev/null >/dev/null
systemctl daemon-reload
systemctl restart kubelet
# Marker read by the validators: without it a failed download would leave the worker at v1.37.0 and the task would grade as solved.
kubelet --version | grep -qx 'Kubernetes v1.36.7' && touch /var/lib/ckx/q20-downgraded
EOF
for i in $(seq 1 40); do
  [ "$(kubectl get node cluster3-worker -o jsonpath='{.status.nodeInfo.kubeletVersion}' 2>/dev/null)" = "v1.36.7" ] && break
  sleep 3
done
exit 0

#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
retry(){ for i in 1 2 3 4 5; do "$@" && return 0; sleep 5; done; return 1; }
wait_api(){ for i in $(seq 1 80); do kubectl get --raw /readyz >/dev/null 2>&1 && return 0; sleep 3; done; return 1; }
node-exec cluster3-worker <<'EOF'
export DEBIAN_FRONTEND=noninteractive
mkdir -p /etc/apt/keyrings
curl -fsSL https://pkgs.k8s.io/core:/stable:/v1.35/deb/Release.key | gpg --dearmor --yes -o /etc/apt/keyrings/kubernetes-apt-keyring.gpg
echo "deb [signed-by=/etc/apt/keyrings/kubernetes-apt-keyring.gpg] https://pkgs.k8s.io/core:/stable:/v1.35/deb/ /" > /etc/apt/sources.list.d/kubernetes.list
for i in 1 2 3; do
  apt-get update -qq </dev/null >/dev/null 2>&1 && \
  apt-get install -y -qq --allow-downgrades -o Dpkg::Options::=--force-confold kubelet=1.35.0-1.1 kubeadm=1.35.0-1.1 </dev/null >/dev/null 2>&1 && break
  sleep 5
done
apt-mark hold kubelet kubeadm </dev/null >/dev/null
systemctl daemon-reload
systemctl restart kubelet
# Marker read by the validators: without it a failed download would leave the
# worker on v1.35.8 and the task would grade as solved.
kubelet --version | grep -qx 'Kubernetes v1.35.0' && mkdir -p /var/lib/ckx && touch /var/lib/ckx/q18-downgraded
EOF
exit 0

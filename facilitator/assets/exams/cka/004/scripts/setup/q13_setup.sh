#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
retry(){ for i in 1 2 3 4 5; do "$@" && return 0; sleep 5; done; return 1; }
wait_api(){ for i in $(seq 1 80); do kubectl get --raw /readyz >/dev/null 2>&1 && return 0; sleep 3; done; return 1; }
node-exec cluster2-worker <<'EOF'
sed -i 's|--config=/var/lib/kubelet/config.yaml|--config=/var/lib/kubelet/kubelet-config.yaml|' /etc/systemd/system/kubelet.service.d/10-kubeadm.conf
systemctl daemon-reload
systemctl disable kubelet >/dev/null 2>&1
systemctl stop kubelet
EOF
exit 0

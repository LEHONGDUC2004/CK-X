#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
retry(){ for i in 1 2 3 4 5; do "$@" && return 0; sleep 5; done; return 1; }
wait_api(){ for i in $(seq 1 80); do kubectl get --raw /readyz >/dev/null 2>&1 && return 0; sleep 3; done; return 1; }
node-exec cluster2-worker <<'EOF'
c=/var/lib/kubelet/config.yaml
sed -i '/^  anonymous:/,/enabled:/ s/enabled: false/enabled: true/' $c
sed -i 's/^  mode: Webhook/  mode: AlwaysAllow/' $c
grep -q '^readOnlyPort:' $c || echo 'readOnlyPort: 10255' >> $c
systemctl restart kubelet
EOF
node-exec cluster2-control-plane "sed -i 's|    - --client-cert-auth=true|    - --client-cert-auth=false|' /etc/kubernetes/manifests/etcd.yaml"
sleep 40
wait_api
exit 0

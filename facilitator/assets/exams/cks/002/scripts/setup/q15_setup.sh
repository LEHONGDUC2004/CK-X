#!/bin/bash
# Q15: kubelet on cluster2-worker with anonymous auth, AlwaysAllow and read-only port; etcd without client-cert-auth
wait_api(){ for i in $(seq 1 80); do kubectl get --raw /readyz >/dev/null 2>&1 && return 0; sleep 3; done; return 1; }
node-exec cluster2-worker <<'EOF'
c=/var/lib/kubelet/config.yaml
sed -i '/^  anonymous:/,/enabled:/ s/enabled: false/enabled: true/' $c
sed -i 's/^  mode: .*/  mode: AlwaysAllow/' $c
sed -i '/^readOnlyPort:/d' $c
echo 'readOnlyPort: 10255' >> $c
systemctl restart kubelet
EOF
node-exec cluster2-control-plane "sed -i 's|^    - --client-cert-auth=.*|    - --client-cert-auth=false|' /etc/kubernetes/manifests/etcd.yaml"
sleep 40
wait_api
exit 0

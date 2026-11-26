#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
ok(){ echo "OK: $*"; exit 0; }
fail(){ echo "ERR: $*"; exit 1; }
node-exec cluster3-worker '[ -f /var/lib/ckx/q18-downgraded ]' || fail "setup never downgraded cluster3-worker (download failed?) - restart the exam"
for i in $(seq 1 12); do
  v=$(kubectl get node cluster3-worker -o jsonpath='{.status.nodeInfo.kubeletVersion}' 2>/dev/null)
  [ "$v" = "v1.35.8" ] && break; sleep 5
done
[ "$v" = "v1.35.8" ] || fail "kubelet $v"
k=$(node-exec cluster3-worker 'kubeadm version -o short')
[ "$k" = "v1.35.8" ] && ok "kubelet+kubeadm v1.35.8" || fail "kubeadm $k"

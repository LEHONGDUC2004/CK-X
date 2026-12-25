#!/bin/bash
. "$(dirname "$0")/_lib.sh"
node-exec cluster3-worker '[ -f /var/lib/ckx/q20-downgraded ]' || fail "setup never downgraded cluster3-worker (download failed?) - restart the exam"
for i in $(seq 1 12); do
  v=$(kubectl get node cluster3-worker -o jsonpath='{.status.nodeInfo.kubeletVersion}' 2>/dev/null)
  [ "$v" = "v1.37.0" ] && break; sleep 5
done
[ "$v" = "v1.37.0" ] || fail "kubelet is $v, expected exactly v1.37.0"
k=$(node-exec cluster3-worker 'kubeadm version -o short')
[ "$k" = "v1.37.0" ] && ok "kubelet and kubeadm v1.37.0" || fail "kubeadm is $k, expected v1.37.0"

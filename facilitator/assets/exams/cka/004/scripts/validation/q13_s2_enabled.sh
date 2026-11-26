#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
ok(){ echo "OK: $*"; exit 0; }
fail(){ echo "ERR: $*"; exit 1; }
r=$(node-exec cluster2-worker 'echo "$(systemctl is-active kubelet)/$(systemctl is-enabled kubelet)"')
[ "$r" = "active/enabled" ] && ok "$r" || fail "kubelet $r"

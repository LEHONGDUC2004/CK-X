#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
ok(){ echo "OK: $*"; exit 0; }
fail(){ echo "ERR: $*"; exit 1; }
for d in api frontend; do
  kubectl -n server rollout status deploy/$d --timeout=90s >/dev/null 2>&1 || fail "$d not rolled out"
  kubectl -n server exec deploy/$d -- dmesg 2>/dev/null | grep -qi gvisor || fail "$d not running in gVisor"
done
ok "sandboxed"

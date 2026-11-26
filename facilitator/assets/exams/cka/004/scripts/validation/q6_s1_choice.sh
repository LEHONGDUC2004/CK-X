#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
ok(){ echo "OK: $*"; exit 0; }
fail(){ echo "ERR: $*"; exit 1; }
kubectl -n backend get netpol allow-frontend-pods >/dev/null 2>&1 || fail "allow-frontend-pods not applied"
for p in allow-all-namespaces allow-web-and-ops; do
  kubectl -n backend get netpol $p >/dev/null 2>&1 && fail "$p must not be applied"
done
kubectl -n backend get netpol deny-all >/dev/null 2>&1 && ok "correct policy, deny-all kept" || fail "deny-all was removed"

#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
ok(){ echo "OK: $*"; exit 0; }
fail(){ echo "ERR: $*"; exit 1; }
kubectl -n scan get pod web-legacy >/dev/null 2>&1 && fail "vulnerable pods not handled yet"
for p in toolbox infra; do
  kubectl -n scan get pod $p >/dev/null 2>&1 || fail "$p was deleted but its image is clean"
done
ok "clean pods kept"

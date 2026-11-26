#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
ok(){ echo "OK: $*"; exit 0; }
fail(){ echo "ERR: $*"; exit 1; }
kubectl -n gw-migrate get ingress web >/dev/null 2>&1 && fail "Ingress web still exists" || ok "Ingress deleted"

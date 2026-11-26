#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
ok(){ echo "OK: $*"; exit 0; }
fail(){ echo "ERR: $*"; exit 1; }
for p in web-legacy httpd-old; do
  kubectl -n scan get pod $p >/dev/null 2>&1 && fail "$p still exists"
done
ok "vulnerable pods deleted"

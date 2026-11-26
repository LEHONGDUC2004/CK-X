#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
ok(){ echo "OK: $*"; exit 0; }
fail(){ echo "ERR: $*"; exit 1; }
kubectl -n public exec deploy/client -- wget -qO- -T 3 http://web.prod >/dev/null 2>&1 && fail "ingress to prod/web still allowed"
ok "ingress blocked"

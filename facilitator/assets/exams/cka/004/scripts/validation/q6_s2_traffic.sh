#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
ok(){ echo "OK: $*"; exit 0; }
fail(){ echo "ERR: $*"; exit 1; }
kubectl -n frontend exec deploy/frontend -- wget -qO- -T 3 http://backend.backend.svc.cluster.local >/dev/null 2>&1 || fail "frontend -> backend blocked"
kubectl -n monitoring exec deploy/probe -- wget -qO- -T 3 http://backend.backend.svc.cluster.local >/dev/null 2>&1 && fail "monitoring -> backend should be blocked"
ok "traffic as expected"

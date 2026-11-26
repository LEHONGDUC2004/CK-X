#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
ok(){ echo "OK: $*"; exit 0; }
fail(){ echo "ERR: $*"; exit 1; }
kubectl -n lamp rollout status deploy/lamp-deployment --timeout=60s >/dev/null 2>&1 || fail "rollout not complete"
u=$(kubectl -n lamp exec deploy/lamp-deployment -- id -u 2>/dev/null)
[ "$u" = "20000" ] && ok "uid 20000" || fail "uid=$u"

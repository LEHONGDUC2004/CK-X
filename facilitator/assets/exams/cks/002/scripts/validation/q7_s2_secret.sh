#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
ok(){ echo "OK: $*"; exit 0; }
fail(){ echo "ERR: $*"; exit 1; }
u=$(kubectl -n security get secret app-secret -o jsonpath='{.data.username}' 2>/dev/null | base64 -d)
p=$(kubectl -n security get secret app-secret -o jsonpath='{.data.password}' 2>/dev/null | base64 -d)
[ "$u" = "appuser" ] && [ "$p" = 'Sup3rS3cret!' ] && ok "app-secret ok" || fail "username=$u password mismatch"

#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
ok(){ echo "OK: $*"; exit 0; }
fail(){ echo "ERR: $*"; exit 1; }
v=$(kubectl get runtimeclass untrusted -o jsonpath='{.handler}' 2>/dev/null)
[ "$v" = "runsc" ] && ok "handler runsc" || fail "handler=$v"

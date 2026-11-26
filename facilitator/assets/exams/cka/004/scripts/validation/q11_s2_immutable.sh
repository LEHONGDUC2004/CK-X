#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
ok(){ echo "OK: $*"; exit 0; }
fail(){ echo "ERR: $*"; exit 1; }
v=$(kubectl -n nginx-static get cm nginx-config -o jsonpath='{.immutable}' 2>/dev/null)
[ "$v" = "true" ] && ok "immutable" || fail "immutable=$v"

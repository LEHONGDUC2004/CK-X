#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
ok(){ echo "OK: $*"; exit 0; }
fail(){ echo "ERR: $*"; exit 1; }
v=$(kubectl -n mariadb get pvc mariadb -o jsonpath='{.spec.accessModes[0]}/{.spec.resources.requests.storage}' 2>/dev/null)
[ "$v" = "ReadWriteOnce/250Mi" ] && ok "$v" || fail "pvc=$v"

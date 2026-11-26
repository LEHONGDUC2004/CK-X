#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
ok(){ echo "OK: $*"; exit 0; }
fail(){ echo "ERR: $*"; exit 1; }
v=$(kubectl -n mariadb get pvc mariadb -o jsonpath='{.status.phase}/{.spec.volumeName}' 2>/dev/null)
[ "$v" = "Bound/mariadb-pv" ] && ok "$v" || fail "pvc phase/volume=$v"

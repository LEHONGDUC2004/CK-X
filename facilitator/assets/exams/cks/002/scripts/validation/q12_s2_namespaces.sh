#!/bin/bash
. "$(dirname "$0")/_lib.sh"
wait_api || fail "API server not ready"
ns=audit-probe-$RANDOM
kubectl create namespace $ns >/dev/null 2>&1 || fail "cannot create namespace"
kubectl delete namespace $ns --wait=false >/dev/null 2>&1
sleep 3
out=$(node-exec cluster2-control-plane "f=/var/log/kubernetes/audit-logs.txt; [ -s \$f ] || { echo 'no audit log file on the node'; exit 1; }; grep '\"resource\":\"namespaces\"' \$f | grep '\"name\":\"$ns\"' | grep '\"verb\":\"create\"' | grep -q '\"level\":\"RequestResponse\"' && echo ok || { echo 'namespace create not logged at RequestResponse'; exit 1; }")
[ "$out" = "ok" ] && ok "namespaces at RequestResponse" || fail "$out"

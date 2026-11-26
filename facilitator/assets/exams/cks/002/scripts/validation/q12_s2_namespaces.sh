#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
ok(){ echo "OK: $*"; exit 0; }
fail(){ echo "ERR: $*"; exit 1; }
wait_api(){ for i in $(seq 1 40); do kubectl get --raw /readyz >/dev/null 2>&1 && return 0; sleep 3; done; return 1; }
wait_api || fail "API server not ready"
ns=audit-probe-$RANDOM
kubectl create namespace $ns >/dev/null 2>&1 || fail "cannot create namespace"
kubectl delete namespace $ns --wait=false >/dev/null 2>&1
sleep 3
out=$(node-exec cluster2-control-plane "f=/var/log/kubernetes/audit-logs.txt; [ -s \$f ] || { echo 'no audit log file'; exit 1; }; grep '\"resource\":\"namespaces\"' \$f | grep '\"name\":\"$ns\"' | grep '\"verb\":\"create\"' | grep -q '\"level\":\"RequestResponse\"' && echo ok || { echo 'namespace create not logged at RequestResponse'; exit 1; }")
[ "$out" = "ok" ] && ok "namespaces at RequestResponse" || fail "$out"

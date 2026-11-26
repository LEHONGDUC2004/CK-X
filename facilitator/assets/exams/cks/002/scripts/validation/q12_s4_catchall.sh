#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
ok(){ echo "OK: $*"; exit 0; }
fail(){ echo "ERR: $*"; exit 1; }
kubectl -n kube-public get serviceaccounts >/dev/null 2>&1
sleep 3
out=$(node-exec cluster2-control-plane "grep '\"resource\":\"serviceaccounts\"' /var/log/kubernetes/audit-logs.txt | grep '\"namespace\":\"kube-public\"' | grep '\"verb\":\"list\"' | tail -1 | grep -o '\"level\":\"[A-Za-z]*\"'")
[ "$out" = '"level":"Metadata"' ] && ok "catch-all Metadata" || fail "list serviceaccounts logged as: ${out:-not logged}"

#!/bin/bash
. "$(dirname "$0")/_lib.sh"
ip=$(kubectl get pod kv-0 -n kvstore -o jsonpath='{.status.podIP}' 2>/dev/null)
[[ -n $ip ]] || fail "Pod kv-0 not found"
for _ in $(seq 1 10); do
    kubectl exec kv-1 -n kvstore -- nslookup kv-0.kv.kvstore.svc.cluster.local 2>/dev/null | grep -q "Address: $ip" && exit 0
    sleep 3
done
fail "kv-0.kv.kvstore.svc.cluster.local does not resolve to Pod kv-0"

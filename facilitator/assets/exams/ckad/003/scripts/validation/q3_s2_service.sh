#!/bin/bash
. "$(dirname "$0")/_lib.sh"
kubectl get svc db -n orders >/dev/null 2>&1 || fail "Service db not found in namespace orders"
for _ in $(seq 1 10); do
    s=$(kubectl get endpointslices -n orders -l kubernetes.io/service-name=db -o json | jq -r '"\([.items[].endpoints[]? | select(.conditions.ready)] | length)|\([.items[].ports[]?.port] | unique | join(","))"')
    [[ $s == '1|5432' ]] && exit 0
    sleep 3
done
fail "Service db ready endpoints|ports = $s (expected: 1|5432)"

#!/bin/bash
. "$(dirname "$0")/_lib.sh"
kubectl get svc store -n store >/dev/null 2>&1 || fail "Service store not found in namespace store"
for _ in $(seq 1 10); do
    s=$(kubectl get endpointslices -n store -l kubernetes.io/service-name=store -o json | jq -r '"\([.items[].endpoints[]? | select(.conditions.ready)] | length)|\([.items[].ports[]?.port] | unique | join(","))"')
    [[ $s == '2|80' ]] && exit 0
    sleep 3
done
fail "Service store ready endpoints|ports = $s (expected: 2|80)"

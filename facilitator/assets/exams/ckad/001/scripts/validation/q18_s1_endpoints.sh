#!/bin/bash
. "$(dirname "$0")/_lib.sh"
kubectl get svc ledger -n ledger >/dev/null 2>&1 || fail "Service ledger not found in namespace ledger"
for _ in $(seq 1 10); do
    s=$(kubectl get endpointslices -n ledger -l kubernetes.io/service-name=ledger -o json | jq -r '"\([.items[].endpoints[]? | select(.conditions.ready)] | length)|\([.items[].ports[]?.port] | unique | join(","))"')
    [[ $s == '2|80' ]] && exit 0
    sleep 3
done
fail "Service ledger ready endpoints|ports = $s (expected: 2|80)"

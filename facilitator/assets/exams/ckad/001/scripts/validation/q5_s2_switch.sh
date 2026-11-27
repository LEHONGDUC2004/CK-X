#!/bin/bash
. "$(dirname "$0")/_lib.sh"
sel=$(kubectl get svc pay -n payments -o json 2>/dev/null | jq -c .spec.selector) || fail "Service pay not found in namespace payments"
[[ $sel == '{"app":"pay","color":"green"}' ]] || fail "Service pay selector is $sel (expected: app=pay, color=green)"
green=$(live_pods pay-green payments | sort)
for _ in $(seq 1 10); do
    eps=$(kubectl get endpointslices -n payments -l kubernetes.io/service-name=pay -o json | jq -r '[.items[].endpoints[]? | select(.conditions.ready) | .targetRef.name] | sort | .[]')
    [[ -n $eps && $eps == "$green" ]] && exit 0
    sleep 3
done
fail "Service pay does not route to exactly the pay-green Pods"

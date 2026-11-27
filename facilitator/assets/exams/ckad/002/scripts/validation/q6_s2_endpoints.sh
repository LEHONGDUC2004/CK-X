#!/bin/bash
. "$(dirname "$0")/_lib.sh"
kubectl get deploy web-v2 -n canary >/dev/null 2>&1 || fail "Deployment web-v2 not found in namespace canary"
v2=$(live_pods web-v2 canary)
for _ in $(seq 1 20); do
    ips=$(kubectl get endpointslices -n canary -l kubernetes.io/service-name=web -o json | jq -r '[.items[].endpoints[]? | select(.conditions.ready) | .targetRef.name] | .[]')
    n=$(grep -c . <<<"$ips")
    if [[ $n -eq 5 ]] && grep -qxF -f <(echo "$v2") <<<"$ips"; then exit 0; fi
    sleep 3
done
fail "Service web has $n ready endpoints (expected 5, including the web-v2 Pod)"

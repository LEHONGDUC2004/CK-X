#!/bin/bash
. "$(dirname "$0")/_lib.sh"
kubectl get svc api -n storefront >/dev/null 2>&1 || fail "Service api not found in namespace storefront"
rollout_ok api storefront || fail "Deployment api is not ready"
want=$(live_pods api storefront | sort | tr '\n' ' ')
for _ in $(seq 1 10); do
    got=$(kubectl get endpoints api -n storefront -o json | jq -r '[.subsets[]?.addresses[]?.targetRef.name] | sort | .[]' | tr '\n' ' ')
    [[ -n $got && $got == "$want" ]] && exit 0; sleep 3
done
fail "Service api has endpoints '$got' (expected the api Pods: $want)"

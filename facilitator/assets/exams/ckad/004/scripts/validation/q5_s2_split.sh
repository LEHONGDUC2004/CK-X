#!/bin/bash
. "$(dirname "$0")/_lib.sh"
kubectl get deploy shop-v2 -n shop >/dev/null 2>&1 || fail "Deployment shop-v2 not found in namespace shop"
r=$(kubectl get deploy shop-v1 -n shop -o jsonpath='{.spec.replicas}' 2>/dev/null) || fail "Deployment shop-v1 not found"
[[ $r == 8 ]] || fail "shop-v1 has $r replicas (expected 8)"
rollout_ok shop-v1 shop || fail "Deployment shop-v1 is not fully rolled out"
for _ in $(seq 1 10); do
    names=$(kubectl get endpoints shop -n shop -o json | jq -r '.subsets[]?.addresses[]?.targetRef.name')
    n=$(wc -w <<<"$names"); [[ $n -eq 10 ]] && break; sleep 3
done
[[ $n -eq 10 ]] || fail "Service shop has $n ready endpoints (expected 10)"
v2=$(for p in $names; do kubectl get pod "$p" -n shop -o jsonpath='{.metadata.labels.version}{"\n"}'; done | grep -c '^v2$')
[[ $v2 -eq 2 ]] || fail "$v2 of the 10 endpoints are shop-v2 Pods (expected 2)"

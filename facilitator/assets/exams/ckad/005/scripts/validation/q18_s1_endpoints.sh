#!/bin/bash
. "$(dirname "$0")/_lib.sh"
kubectl get svc api -n core >/dev/null 2>&1 || fail "Service api not found in namespace core"
for _ in $(seq 1 10); do
    e=$(kubectl get endpoints api -n core -o json | jq -c '[.subsets[]? | select((.addresses // [])|length>0) | .ports[]?.port]')
    [[ $e == *8080* ]] && exit 0; sleep 3
done
fail "Service api has no ready endpoint on port 8080 (ports: $e)"

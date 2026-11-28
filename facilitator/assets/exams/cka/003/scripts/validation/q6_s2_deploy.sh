#!/bin/bash
. "$(dirname "$0")/_lib.sh"
d=$(kubectl get deploy stats -n stats6 -o json 2>/dev/null) || fail "Deployment stats not found in namespace stats6"
jq -e '.spec.replicas==2 and .spec.template.spec.containers[0].image=="nginx:1.26-alpine"' <<<"$d" >/dev/null || fail "stats runs $(jq -r '.spec.replicas' <<<"$d") x $(jq -r '.spec.template.spec.containers[0].image' <<<"$d")"
rollout_ok stats stats6 || fail "Deployment stats is not fully rolled out"

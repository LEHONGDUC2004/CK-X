#!/bin/bash
. "$(dirname "$0")/_lib.sh"
d=$(kubectl get deploy pay-green -n payments -o json 2>/dev/null) || fail "Deployment pay-green not found in namespace payments"
s=$(jq -r '"\(.spec.replicas)|\(.spec.template.spec.containers[0].image)|\(.spec.template.metadata.labels.app)|\(.spec.template.metadata.labels.color)"' <<<"$d")
[[ $s == '3|nginx:1.26-alpine|pay|green' ]] || fail "pay-green replicas|image|app|color = $s (expected: 3|nginx:1.26-alpine|pay|green)"
rollout_ok pay-green payments || fail "Deployment pay-green is not ready"

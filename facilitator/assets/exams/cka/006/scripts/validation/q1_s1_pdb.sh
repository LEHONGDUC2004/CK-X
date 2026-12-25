#!/bin/bash
. "$(dirname "$0")/_lib.sh"
p=$(kubectl get pdb pay-pdb -n pdb1 -o json 2>/dev/null) || fail "PodDisruptionBudget pay-pdb not found in namespace pdb1"
# status, not spec: matchExpressions and percentages are as good as matchLabels and numbers
for _ in $(seq 1 10); do
    jq -e '.status.expectedPods==3 and .status.desiredHealthy==2' <<<"$p" >/dev/null && exit 0
    sleep 2; p=$(kubectl get pdb pay-pdb -n pdb1 -o json)
done
fail "pay-pdb does not keep 2 Pods of pay available: $(jq -c '[.spec,.status]' <<<"$p")"

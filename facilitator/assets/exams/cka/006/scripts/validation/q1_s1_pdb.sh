#!/bin/bash
. "$(dirname "$0")/_lib.sh"
p=$(kubectl get pdb pay-pdb -n pdb1 -o json 2>/dev/null) || fail "PodDisruptionBudget pay-pdb not found in namespace pdb1"
jq -e '(.spec.minAvailable==2 or .spec.maxUnavailable==1) and .spec.selector.matchLabels.app=="pay"' <<<"$p" >/dev/null || fail "pay-pdb does not keep 2 Pods of pay available: $(jq -c .spec <<<"$p")"

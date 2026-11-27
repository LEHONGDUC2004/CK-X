#!/bin/bash
. "$(dirname "$0")/_lib.sh"
s=$(kubectl get pdb legacy-pdb -n legacy-apps -o jsonpath='{.spec.minAvailable}|{.spec.selector.matchLabels.app}' 2>/dev/null) || fail "PodDisruptionBudget legacy-pdb not found in namespace legacy-apps"
[[ $s == '1|legacy' ]] || fail "PDB legacy-pdb minAvailable|selector = $s (expected: 1|legacy)"

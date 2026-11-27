#!/bin/bash
. "$(dirname "$0")/_lib.sh"
kubectl get deploy reports -n reports-db >/dev/null 2>&1 || fail "Deployment reports not found in namespace reports-db"
rollout_ok reports reports-db || fail "Deployment reports rollout is not complete"
v=$(kubectl exec "$(live_pods reports reports-db | head -1)" -n reports-db -- printenv VERSION 2>/dev/null)
[[ $v == 2 ]] || fail "The running reports Pod has VERSION=$v (expected: 2)"

#!/bin/bash
. "$(dirname "$0")/_lib.sh"
[[ $(kubectl get resourcequota compute-quota -n quota -o json 2>/dev/null | jq -cS .spec) == "$(cat /var/lib/ckx/q15-quota.json)" ]] || fail "ResourceQuota compute-quota was changed or deleted"
[[ $(kubectl get limitrange container-limits -n quota -o json 2>/dev/null | jq -cS .spec) == "$(cat /var/lib/ckx/q15-limits.json)" ]] || fail "LimitRange container-limits was changed or deleted"
rollout_ok batch quota || fail "Deployment batch does not run 2 ready replicas"
[[ $(kubectl get deploy batch -n quota -o jsonpath='{.status.readyReplicas}') == 2 ]] || fail "Deployment batch does not run 2 ready replicas"

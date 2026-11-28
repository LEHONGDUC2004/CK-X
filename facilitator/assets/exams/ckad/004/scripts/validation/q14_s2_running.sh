#!/bin/bash
. "$(dirname "$0")/_lib.sh"
q=$(kubectl get resourcequota compute -n heavy -o json 2>/dev/null) || fail "ResourceQuota compute not found (it must not be changed)"
jq -e '.spec.hard=={"limits.cpu":"1","limits.memory":"1Gi","requests.cpu":"600m","requests.memory":"600Mi"}' <<<"$q" >/dev/null || fail "ResourceQuota compute was changed: $(jq -c .spec.hard <<<"$q")"
kubectl get deploy heavy -n heavy >/dev/null 2>&1 || fail "Deployment heavy not found in namespace heavy"
rollout_ok heavy heavy || fail "Deployment heavy does not run 3 ready Pods"

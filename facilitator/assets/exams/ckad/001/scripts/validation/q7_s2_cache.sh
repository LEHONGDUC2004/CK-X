#!/bin/bash
. "$(dirname "$0")/_lib.sh"
st=$(helm ls -a -n monitoring -o json 2>/dev/null | jq -r '.[] | select(.name=="cache") | "\(.chart)|\(.status)"')
[[ $st == cache-*'|deployed' ]] || fail "Release cache chart|status = ${st:-missing} (expected: cache-<version>|deployed)"
v=$(helm get values cache -n monitoring --all -o json 2>/dev/null | jq -r '"\(.replicaCount)|\(.podLabels.tier)"')
[[ $v == '2|cache' ]] || fail "Release cache replicaCount|podLabels.tier = $v (expected: 2|cache, from /opt/course/7/values.yaml)"
rollout_ok cache monitoring || fail "Deployment cache is not ready"
[[ $(kubectl get deploy cache -n monitoring -o jsonpath='{.status.readyReplicas}') == 2 ]] || fail "Deployment cache does not run 2 ready replicas"

#!/bin/bash
. "$(dirname "$0")/_lib.sh"
[[ $(kubectl get quota compute -n team2 -o jsonpath='{.spec.hard.limits\.memory}') == 1Gi ]] || fail "ResourceQuota compute was changed"
kubectl get limitrange -n team2 -o json | ckx_jq -e 'any(.items[].spec.limits[]; .type=="Container" and .default.memory=="128Mi" and .defaultRequest.memory=="64Mi")' >/dev/null || fail "no LimitRange in team2 gives containers default memory 128Mi / 64Mi"
[[ $(kubectl get deploy burst -n team2 -o json | jq -c '.spec.template.spec.containers[0].resources') == '{}' ]] || fail "Deployment burst was changed"
for _ in $(seq 1 20); do [[ $(kubectl get deploy burst -n team2 -o jsonpath='{.status.availableReplicas}') == 3 ]] && exit 0; sleep 3; done
fail "burst does not run 3 Pods"

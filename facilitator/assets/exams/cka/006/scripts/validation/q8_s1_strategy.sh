#!/bin/bash
. "$(dirname "$0")/_lib.sh"
[[ $(kubectl get quota pods -n roll8 -o jsonpath='{.spec.hard.pods}' 2>/dev/null) == 3 ]] || fail "ResourceQuota pods was changed"
d=$(kubectl get deploy web -n roll8 -o json 2>/dev/null) || fail "Deployment web not found"
jq -e '.spec.replicas==3 and (.spec.strategy.type=="Recreate" or (((.spec.strategy.rollingUpdate.maxSurge // "25%")|tostring) as $s | ($s=="0" or $s=="0%")))' <<<"$d" >/dev/null || fail "the strategy of web still needs more than 3 Pods during the rollout"

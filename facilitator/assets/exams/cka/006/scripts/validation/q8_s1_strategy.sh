#!/bin/bash
. "$(dirname "$0")/_lib.sh"
[[ $(kubectl get quota pods -n roll8 -o jsonpath='{.spec.hard.pods}' 2>/dev/null) == 3 ]] || fail "ResourceQuota pods was changed"
d=$(kubectl get deploy web -n roll8 -o json 2>/dev/null) || fail "Deployment web not found"
# Within 3 Pods the rollout moves only if no surge is needed or an old Pod may go first (25% of 3 rounds down to 0).
jq -e '.spec.strategy as $s | .spec.replicas==3 and ($s.type=="Recreate"
    or ($s.rollingUpdate.maxSurge // "25%" | tostring | . == "0" or . == "0%")
    or ($s.rollingUpdate.maxUnavailable // "25%" | tostring | if endswith("%") then (rtrimstr("%")|tonumber)*3 >= 100 else tonumber >= 1 end))' <<<"$d" >/dev/null || fail "the strategy of web still needs more than 3 Pods during the rollout"

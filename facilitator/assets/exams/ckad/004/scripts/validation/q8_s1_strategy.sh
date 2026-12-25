#!/bin/bash
. "$(dirname "$0")/_lib.sh"
d=$(kubectl get deploy queue -n queue -o json 2>/dev/null) || fail "Deployment queue not found in namespace queue"
jq -e '.spec.strategy.type=="RollingUpdate" and ((.spec.strategy.rollingUpdate.maxSurge|tostring) as $s | $s=="1" or $s=="25%")' <<<"$d" >/dev/null || fail "maxSurge is $(jq -r .spec.strategy.rollingUpdate.maxSurge <<<"$d") (expected 1)"
jq -e '(.spec.strategy.rollingUpdate.maxUnavailable|tostring) as $u | $u=="0" or $u=="0%"' <<<"$d" >/dev/null || fail "maxUnavailable is $(jq -r .spec.strategy.rollingUpdate.maxUnavailable <<<"$d") (expected 0)"
jq -e '.spec.minReadySeconds==5' <<<"$d" >/dev/null || fail "minReadySeconds is $(jq -r .spec.minReadySeconds <<<"$d") (expected 5)"
jq -e '.spec.revisionHistoryLimit==3' <<<"$d" >/dev/null || fail "revisionHistoryLimit is $(jq -r .spec.revisionHistoryLimit <<<"$d") (expected 3)"

#!/bin/bash
. "$(dirname "$0")/_lib.sh"
d=$(kubectl get deploy pinger -n pinger -o json 2>/dev/null) || fail "Deployment pinger not found in namespace pinger"
r=$(jq -c '.spec.template.spec.containers[] | select(.name=="app") | .readinessProbe // empty' <<<"$d")
[[ -n $r ]] || fail "container app has no readiness probe"
jq -e '(.httpGet.path // "")=="/" and ((.httpGet.port|tostring)=="80" or .httpGet.port=="http")' <<<"$r" >/dev/null || fail "readiness probe is not httpGet / on port 80: $r"
jq -e '(.periodSeconds // 10)==5' <<<"$r" >/dev/null || fail "readiness periodSeconds is $(jq -r '.periodSeconds // 10' <<<"$r") (expected 5)"

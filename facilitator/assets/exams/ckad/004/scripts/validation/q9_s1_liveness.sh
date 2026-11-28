#!/bin/bash
. "$(dirname "$0")/_lib.sh"
d=$(kubectl get deploy pinger -n pinger -o json 2>/dev/null) || fail "Deployment pinger not found in namespace pinger"
l=$(jq -c '.spec.template.spec.containers[] | select(.name=="app") | .livenessProbe.httpGet // empty' <<<"$d")
[[ -n $l ]] || fail "container app has no httpGet liveness probe"
jq -e '(.path // "/")=="/" and ((.port|tostring)=="80" or .port=="http")' <<<"$l" >/dev/null || fail "liveness probe is $l (expected path / on the port the app listens on)"

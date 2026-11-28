#!/bin/bash
. "$(dirname "$0")/_lib.sh"
r=$(kubectl get deploy shop -n shop8 -o json 2>/dev/null | jq -c '.spec.template.spec.containers[0].readinessProbe // empty')
[[ -n $r ]] || fail "the readiness probe of shop was removed"
jq -e '(.httpGet.path=="/" or .httpGet.path=="/ready") and ((.httpGet.port|tostring)=="80")' <<<"$r" >/dev/null || fail "readiness probe $r does not check a path that answers 200"

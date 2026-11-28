#!/bin/bash
. "$(dirname "$0")/_lib.sh"
s=$(kubectl get sts kv -n kv -o json 2>/dev/null) || fail "StatefulSet kv not found in namespace kv"
r=$(jq -c '.spec.template.spec.containers[0].readinessProbe // empty' <<<"$s")
[[ -n $r ]] || fail "container kv has no readiness probe any more"
jq -e '((.tcpSocket.port // .httpGet.port)|tostring)=="6379"' <<<"$r" >/dev/null || fail "readiness probe checks $r (the app listens on 6379)"

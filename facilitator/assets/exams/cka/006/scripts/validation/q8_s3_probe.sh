#!/bin/bash
. "$(dirname "$0")/_lib.sh"
r=$(kubectl get deploy web -n roll8 -o json 2>/dev/null | jq -c '.spec.template.spec.containers[0].readinessProbe // empty')
jq -e '.tcpSocket != null and ((.tcpSocket.port|tostring)=="80")' <<<"$r" >/dev/null || fail "readiness probe is $r (expected the TCP check on port 80)"

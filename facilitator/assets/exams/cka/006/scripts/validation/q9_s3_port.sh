#!/bin/bash
. "$(dirname "$0")/_lib.sh"
d=$(kubectl get ds log-agent -n logging9 -o json 2>/dev/null) || fail "DaemonSet log-agent not found in namespace logging9"
jq -e '[.spec.template.spec.containers[].ports[]?.hostPort // empty] | index(9100) | not' <<<"$d" >/dev/null || fail "log-agent still asks for host port 9100, which node-exporter holds"
[[ $(kubectl get ds node-exporter -n logging9 -o jsonpath='{.spec.template.spec.containers[0].ports[0].hostPort}') == 9100 ]] || fail "node-exporter was changed"

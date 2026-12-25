#!/bin/bash
. "$(dirname "$0")/_lib.sh"
d=$(kubectl get ds log-agent -n logging9 -o json 2>/dev/null) || fail "DaemonSet log-agent not found in namespace logging9"
jq -e 'any(.spec.template.spec.tolerations[]?; (.key=="node-role.kubernetes.io/control-plane" and (.operator=="Exists" or (.value // "")=="")) or (.key==null and .operator=="Exists"))' <<<"$d" >/dev/null || fail "log-agent does not tolerate the control-plane taint"

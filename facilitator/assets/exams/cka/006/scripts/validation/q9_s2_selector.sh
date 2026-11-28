#!/bin/bash
. "$(dirname "$0")/_lib.sh"
d=$(kubectl get ds log-agent -n logging9 -o json 2>/dev/null) || fail "DaemonSet log-agent not found in namespace logging9"
sel=$(jq -r '.spec.template.spec.nodeSelector // {} | to_entries | map("\(.key)=\(.value)") | join(",")' <<<"$d")
n=$(kubectl get nodes ${sel:+-l "$sel"} -o name | wc -l); t=$(kubectl get nodes -o name | wc -l)
[[ $n == "$t" ]] || fail "the nodeSelector '$sel' of log-agent matches $n of $t nodes"

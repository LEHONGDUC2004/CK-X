#!/bin/bash
. "$(dirname "$0")/_lib.sh"
d=$(kubectl get deploy reports -n reports9 -o json 2>/dev/null) || fail "Deployment reports not found in namespace reports9"
sel=$(jq -r '.spec.template.spec.nodeSelector // {} | to_entries | map("\(.key)=\(.value)") | join(",")' <<<"$d")
n=$(kubectl get nodes -l "${sel:-kubernetes.io/os=linux}" -o name | grep -vc control-plane)
[[ $n -ge 1 ]] || fail "no worker node matches the nodeSelector '$sel' of reports"

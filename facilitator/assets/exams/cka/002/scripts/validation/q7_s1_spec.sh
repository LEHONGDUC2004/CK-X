#!/bin/bash
. "$(dirname "$0")/_lib.sh"
d=$(kubectl get ds node-agent -n agents7 -o json 2>/dev/null) || fail "DaemonSet node-agent not found in namespace agents7"
jq -e 'any(.spec.template.spec.tolerations[]?; (.key=="node-role.kubernetes.io/control-plane" and (.operator=="Exists" or .operator==null)) or (.operator=="Exists" and .key==null))' <<<"$d" >/dev/null || fail "node-agent does not tolerate the control-plane taint"
jq -e '.spec.updateStrategy | (.type // "RollingUpdate")=="RollingUpdate" and ((.rollingUpdate.maxSurge // 0)|tostring)=="1" and (.rollingUpdate.maxUnavailable | tostring | . == "0" or . == "0%")' <<<"$d" >/dev/null \
    || fail "node-agent does not start the new Pod before stopping the old one, on 1 node at a time"
jq -e '.spec.template.spec.containers[0] | .image=="busybox:1.36" and ((.command // []) + (.args // []) | .[0] |= (. // "" | sub("^/bin/"; ""))) == ["sh","-c","exec sleep 86400"]' <<<"$d" >/dev/null \
    || fail "node-agent does not run busybox:1.36 with sh -c 'exec sleep 86400'"

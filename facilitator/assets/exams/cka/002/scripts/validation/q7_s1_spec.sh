#!/bin/bash
. "$(dirname "$0")/_lib.sh"
d=$(kubectl get ds node-agent -n agents7 -o json 2>/dev/null) || fail "DaemonSet node-agent not found in namespace agents7"
jq -e 'any(.spec.template.spec.tolerations[]?; (.key=="node-role.kubernetes.io/control-plane" and (.operator=="Exists" or .operator==null)) or (.operator=="Exists" and .key==null))' <<<"$d" >/dev/null || fail "node-agent does not tolerate the control-plane taint"
jq -e '(.spec.updateStrategy.type // "RollingUpdate")=="RollingUpdate" and ((.spec.updateStrategy.rollingUpdate.maxUnavailable // 1)|tostring)=="1"' <<<"$d" >/dev/null || fail "node-agent may replace more than 1 Pod at a time"

#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
ok(){ echo "OK: $*"; exit 0; }
fail(){ echo "ERR: $*"; exit 1; }
j=$(kubectl get deploy synergy-leverager -o json 2>/dev/null) || fail "deployment missing"
n=$(echo "$j" | jq '[(.spec.template.spec.containers // [])[], (.spec.template.spec.initContainers // [])[] | select(.name=="sidecar" or .name=="synergy-leverager") | .volumeMounts[]? | select(.name=="log" and .mountPath=="/var/log")] | length')
echo "$j" | jq -e '.spec.template.spec.volumes[]? | select(.name=="log")' >/dev/null || fail "volume log not defined"
[ "$n" -ge 2 ] && ok "mounted in both" || fail "log volume mounted in $n container(s)"

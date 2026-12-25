#!/bin/bash
. "$(dirname "$0")/_lib.sh"
. "$(dirname "$0")/q4_lib.sh"
d=$(kubectl get ds node-probe -n probes -o json 2>/dev/null) || fail "DaemonSet node-probe not found in namespace probes"
jq -e '.spec.template.spec.nodeSelector.disk=="ssd" or any(.spec.template.spec.affinity.nodeAffinity.requiredDuringSchedulingIgnoredDuringExecution.nodeSelectorTerms[]?.matchExpressions[]?; .key=="disk" and .operator=="In" and .values==["ssd"])' <<<"$d" >/dev/null \
    || fail "DaemonSet node-probe does not select nodes with disk=ssd"
jq -e 'any(.spec.template.spec.containers[]; .image=="busybox:1.36")' <<<"$d" >/dev/null || fail "DaemonSet node-probe does not use image busybox:1.36"
for _ in $(seq 1 20); do
    n=$(kubectl get pods -n probes -o json | jq -r '[.items[] | select(.metadata.deletionTimestamp==null and (.metadata.ownerReferences[0].name // "")=="node-probe") | .spec.nodeName // "-"] | join(" ")')
    [[ $n == "$worker" ]] && exit 0; sleep 3
done
fail "node-probe Pods run on '$n' (expected exactly one Pod on $worker)"

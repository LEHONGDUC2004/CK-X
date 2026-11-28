#!/bin/bash
. "$(dirname "$0")/_lib.sh"
. "$(dirname "$0")/q4_lib.sh"
d=$(kubectl get ds node-probe -n probes -o json 2>/dev/null) || fail "DaemonSet node-probe not found in namespace probes"
jq -e 'any(.spec.template.spec.containers[].env[]?; .valueFrom.fieldRef.fieldPath=="spec.nodeName")' <<<"$d" >/dev/null || fail "no env variable takes its value from fieldRef spec.nodeName"
for _ in $(seq 1 20); do
    p=$(kubectl get pods -n probes -o json | jq -r --arg w "$worker" '[.items[] | select(.spec.nodeName==$w and .metadata.deletionTimestamp==null and .status.phase=="Running")][0].metadata.name // empty')
    [[ -n $p ]] && kubectl logs "$p" -n probes 2>/dev/null | grep -qx "probe on $worker" && exit 0; sleep 3
done
fail "no node-probe Pod on $worker printed 'probe on $worker'"

#!/bin/bash
. "$(dirname "$0")/_lib.sh"
c=$(kubectl get pvc scratch-work -n eph5 -o json 2>/dev/null) || fail "PVC scratch-work (created for the Pod) not found"
jq -e 'any(.metadata.ownerReferences[]?; .kind=="Pod" and .name=="scratch") and .status.phase=="Bound"' <<<"$c" >/dev/null || fail "scratch-work is not a Bound claim owned by Pod scratch"
pod_ready scratch eph5 || fail "Pod scratch is not ready"
kubectl exec scratch -n eph5 -- touch /work/ok 2>/dev/null || fail "/work is not writable"

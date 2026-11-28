#!/bin/bash
. "$(dirname "$0")/_lib.sh"
p=$(kubectl get pod writer -n fastdata -o json 2>/dev/null) || fail "Pod writer not found in namespace fastdata"
jq -e 'any(.spec.volumes[]?; .persistentVolumeClaim.claimName=="fast-claim")' <<<"$p" >/dev/null || fail "Pod writer does not use PVC fast-claim"
pod_ready writer fastdata || fail "Pod writer is not running"
[[ $(kubectl exec writer -n fastdata -- cat /data/check.txt 2>/dev/null) == fast-ok ]] || fail "/data/check.txt in Pod writer does not hold fast-ok"

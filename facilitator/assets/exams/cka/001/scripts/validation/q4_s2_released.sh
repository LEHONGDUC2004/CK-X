#!/bin/bash
. "$(dirname "$0")/_lib.sh"
f=/opt/course/4/pv.txt
[[ -s $f ]] || fail "$f does not exist"
pv=$(tr -d ' \n\r' < $f)
p=$(kubectl get pv "$pv" -o json 2>/dev/null) || fail "PersistentVolume '$pv' named in $f not found"
jq -e '.spec.claimRef.namespace=="archive" and .spec.claimRef.name=="reports" and .spec.storageClassName=="retain-sc"' <<<"$p" >/dev/null || fail "PV $pv was not the volume of PVC archive/reports"
jq -e '.spec.persistentVolumeReclaimPolicy=="Retain" and .status.phase=="Released"' <<<"$p" >/dev/null || fail "PV $pv is $(jq -r '"\(.status.phase) \(.spec.persistentVolumeReclaimPolicy)"' <<<"$p") (expected Released Retain)"
kubectl get pvc reports -n archive >/dev/null 2>&1 && fail "PVC reports still exists"
kubectl get pod writer -n archive >/dev/null 2>&1 && fail "Pod writer still exists"
exit 0

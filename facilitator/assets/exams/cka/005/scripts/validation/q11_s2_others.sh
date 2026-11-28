#!/bin/bash
. "$(dirname "$0")/_lib.sh"
for c in orders invoices; do pv=$(kubectl get pvc $c -n prod11 -o jsonpath='{.spec.volumeName}' 2>/dev/null); [[ $(kubectl get pv $pv -o jsonpath='{.spec.persistentVolumeReclaimPolicy}' 2>/dev/null) == Retain ]] || fail "the PVs of prod11 are not Retain yet"; done
pv=$(kubectl get pvc scratch -n other11 -o jsonpath='{.spec.volumeName}')
[[ $(kubectl get pv $pv -o jsonpath='{.spec.persistentVolumeReclaimPolicy}') == Delete ]] || fail "PV $pv of other11/scratch was changed"

#!/bin/bash
. "$(dirname "$0")/_lib.sh"
for c in orders invoices; do
    pv=$(kubectl get pvc $c -n prod11 -o jsonpath='{.spec.volumeName}' 2>/dev/null); [[ -n $pv ]] || fail "PVC prod11/$c is not bound"
    [[ $(kubectl get pv $pv -o jsonpath='{.spec.persistentVolumeReclaimPolicy}') == Retain ]] || fail "PV $pv of prod11/$c is not Retain"
done

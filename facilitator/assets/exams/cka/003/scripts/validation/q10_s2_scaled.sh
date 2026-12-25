#!/bin/bash
. "$(dirname "$0")/_lib.sh"
kubectl get sts ledger10 -n sts10 >/dev/null 2>&1 || fail "StatefulSet ledger10 not found in namespace sts10"
[[ $(kubectl get sts ledger10 -n sts10 -o jsonpath='{.spec.replicas}') == 1 ]] || fail "ledger10 is not scaled to 1"
pod_ready ledger10-0 sts10 || fail "Pod ledger10-0 is not ready"
kubectl wait --for=delete pod/ledger10-1 -n sts10 --timeout=40s >/dev/null 2>&1 || fail "Pod ledger10-1 still exists"
for n in 0 1; do [[ $(kubectl get pvc data-ledger10-$n -n sts10 -o jsonpath='{.status.phase}' 2>/dev/null) == Bound ]] || fail "PVC data-ledger10-$n is missing or not Bound"; done

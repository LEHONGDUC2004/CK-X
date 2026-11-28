#!/bin/bash
. "$(dirname "$0")/_lib.sh"
kubectl get sts ledger -n ledger >/dev/null 2>&1 || fail "StatefulSet ledger not found in namespace ledger"
want=([0]=nginx:1.25-alpine [1]=nginx:1.25-alpine [2]=nginx:1.26-alpine)
for n in 0 1 2; do
    pod_ready ledger-$n ledger || fail "Pod ledger-$n is not ready"
    i=$(kubectl get pod ledger-$n -n ledger -o jsonpath='{.spec.containers[0].image}')
    [[ $i == "${want[$n]}" ]] || fail "Pod ledger-$n runs $i (expected ${want[$n]})"
done

#!/bin/bash
. "$(dirname "$0")/_lib.sh"
kubectl get networkpolicy api-policy -n netpol >/dev/null 2>&1 || fail "NetworkPolicy api-policy not found in namespace netpol"
db=$(kubectl get pod db -n netpol -o jsonpath='{.status.podIP}')
kubectl exec api -n netpol -- nc -z -w 3 "$db" 5432 >/dev/null 2>&1 || fail "api cannot reach db on port 5432"
k=$(kubectl get svc kubernetes -n default -o jsonpath='{.spec.clusterIP}')
kubectl exec api -n netpol -- nc -z -w 3 "$k" 443 >/dev/null 2>&1 && fail "api can reach destinations other than db and DNS (egress is not restricted)"
exit 0

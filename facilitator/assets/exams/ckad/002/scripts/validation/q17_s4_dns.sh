#!/bin/bash
. "$(dirname "$0")/_lib.sh"
kubectl get networkpolicy api-policy -n netpol >/dev/null 2>&1 || fail "NetworkPolicy api-policy not found in namespace netpol"
kubectl exec api -n netpol -- timeout 8 nslookup db.netpol.svc.cluster.local >/dev/null 2>&1 || fail "api cannot resolve DNS names"

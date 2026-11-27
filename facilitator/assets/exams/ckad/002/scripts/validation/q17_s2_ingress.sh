#!/bin/bash
. "$(dirname "$0")/_lib.sh"
kubectl get networkpolicy api-policy -n netpol >/dev/null 2>&1 || fail "NetworkPolicy api-policy not found in namespace netpol"
kubectl exec frontend -n netpol -- wget -qO- -T 3 http://api:8080 2>/dev/null | grep -q api-ok || fail "frontend cannot reach api on port 8080"
ip=$(kubectl get pod api -n netpol -o jsonpath='{.status.podIP}')
r=$(probe curl -s -m 3 "http://$ip:8080") || fail "Check could not run its test Pod (try grading again)"
[[ $r != *api-ok* ]] || fail "Pods other than frontend can reach api on port 8080"

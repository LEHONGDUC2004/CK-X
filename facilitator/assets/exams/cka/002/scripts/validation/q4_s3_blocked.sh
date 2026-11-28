#!/bin/bash
. "$(dirname "$0")/_lib.sh"
kubectl get networkpolicy allow-app -n db4 >/dev/null 2>&1 || fail "NetworkPolicy allow-app not found in namespace db4"
ip=$(kubectl get pods -n db4 -l app=db -o jsonpath='{.items[0].status.podIP}')
[[ $(kubectl exec client -n rogue4 -- curl -s -m 4 "http://$ip:5432" 2>/dev/null) == db-ok ]] && fail "the client in namespace rogue4 can reach db"
exit 0

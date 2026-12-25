#!/bin/bash
. "$(dirname "$0")/_lib.sh"
kubectl get networkpolicy client-egress -n frontend >/dev/null 2>&1 || fail "NetworkPolicy client-egress not found in namespace frontend"
api_reachable || fail "client cannot reach the api Pod (blocking everything does not count)"
ip=$(kubectl get pod admin -n backend -o jsonpath="{.status.podIP}")
kubectl exec client -n frontend -- wget -qO- -T 3 "http://$ip:8080" 2>/dev/null | grep -q admin-ok && fail "client can reach the admin Pod (only api is allowed)"
exit 0

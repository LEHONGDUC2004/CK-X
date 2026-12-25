#!/bin/bash
. "$(dirname "$0")/_lib.sh"
kubectl get networkpolicy client-egress -n frontend >/dev/null 2>&1 || fail "NetworkPolicy client-egress not found in namespace frontend"
api_reachable || fail "client cannot reach the api Pod (blocking everything does not count)"
k=$(kubectl get svc kubernetes -n default -o jsonpath="{.spec.clusterIP}")
kubectl exec client -n frontend -- nc -z -w 3 "$k" 443 >/dev/null 2>&1 && fail "client can reach other destinations (egress is not restricted)"
exit 0

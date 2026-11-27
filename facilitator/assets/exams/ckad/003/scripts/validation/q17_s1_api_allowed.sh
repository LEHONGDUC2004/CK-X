#!/bin/bash
. "$(dirname "$0")/_lib.sh"
kubectl get networkpolicy client-egress -n frontend >/dev/null 2>&1 || fail "NetworkPolicy client-egress not found in namespace frontend"
kubectl wait --for=condition=Ready pod/client -n frontend --timeout=60s >/dev/null 2>&1
ip=$(kubectl get pod api -n backend -o jsonpath="{.status.podIP}")
kubectl exec client -n frontend -- wget -qO- -T 3 "http://$ip:8080" 2>/dev/null | grep -q api-ok || fail "client cannot reach the api Pod in backend on port 8080"

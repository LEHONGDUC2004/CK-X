#!/bin/bash
. "$(dirname "$0")/_lib.sh"
kubectl get networkpolicy api-ingress -n core >/dev/null 2>&1 && kubectl get networkpolicy client-egress -n edge >/dev/null 2>&1 || fail "a NetworkPolicy was deleted"
for _ in 1 2 3; do
    r=$(kubectl exec client -n edge -- curl -s -m 5 http://api.core 2>/dev/null)
    [[ $r == core-api-ok ]] && exit 0; sleep 3
done
fail "curl http://api.core in client returns '$r' (expected core-api-ok)"

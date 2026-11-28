#!/bin/bash
. "$(dirname "$0")/_lib.sh"
kubectl get networkpolicy no-dev -n svc5 >/dev/null 2>&1 || fail "NetworkPolicy no-dev not found in namespace svc5"
ip=$(kubectl get pod web -n svc5 -o jsonpath='{.status.podIP}')
[[ $(kubectl exec client -n dev5 -- curl -s -m 4 -o /dev/null -w '%{http_code}' "http://$ip/" 2>/dev/null) == 200 ]] && fail "namespace dev5 (env=dev) can still reach svc5"
exit 0

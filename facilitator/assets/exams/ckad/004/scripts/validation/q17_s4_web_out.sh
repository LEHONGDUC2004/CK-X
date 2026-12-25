#!/bin/bash
. "$(dirname "$0")/_lib.sh"
ext=$(kubectl get pod ext -n outside -o jsonpath='{.status.podIP}' 2>/dev/null); [[ -n $ext ]] || fail "Pod ext not found in namespace outside"
oth=$(kubectl get pod other -n vault -o jsonpath='{.status.podIP}' 2>/dev/null)
kubectl get pod web -n vault >/dev/null 2>&1 || fail "Pod web not found in namespace vault"
kubectl get pod db -n vault >/dev/null 2>&1 || fail "Pod db not found in namespace vault"
# 5432 too: a rule that allows the port but names no destination must fail
for u in "http://$ext/" "http://$ext:5432/"; do
    r=$(kubectl exec web -n vault -- curl -s -m 4 -o /dev/null -w '%{http_code}' "$u" 2>/dev/null)
    [[ $r == 200 ]] && fail "Pod web can reach Pods outside namespace vault ($u)"
    r=$(kubectl exec db -n vault -- curl -s -m 4 -o /dev/null -w '%{http_code}' "$u" 2>/dev/null)
    [[ $r == 200 ]] && fail "Pod db can connect out ($u)"
done
pod_ready ext outside || fail "Pod ext is not ready"
exit 0

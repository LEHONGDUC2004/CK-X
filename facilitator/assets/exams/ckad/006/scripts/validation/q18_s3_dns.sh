#!/bin/bash
. "$(dirname "$0")/_lib.sh"
n=$(kubectl get networkpolicy ui-egress -n web18 -o json 2>/dev/null) || fail "NetworkPolicy ui-egress was deleted"
jq -e 'any(.spec.egress[]?; (.to // [])==[] and (.ports // [])==[])' <<<"$n" >/dev/null && fail "ui-egress allows all egress"
kubectl get pod ui -n web18 >/dev/null 2>&1 || fail "Pod ui not found in namespace web18"
ok=0; for _ in 1 2 3; do kubectl exec ui -n web18 -- nslookup store.data18.svc.cluster.local >/dev/null 2>&1 && { ok=1; break; }; sleep 3; done
[[ $ok == 1 ]] || fail "Pod ui cannot resolve DNS names"

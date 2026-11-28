#!/bin/bash
. "$(dirname "$0")/_lib.sh"
# a Pod that is already terminating counts as deleted once it is gone within 45s
dt=$(kubectl get pod ledger-api -n fin -o jsonpath='{.metadata.deletionTimestamp}' 2>/dev/null) && {
    [[ -n $dt ]] && kubectl wait --for=delete pod/ledger-api -n fin --timeout=45s >/dev/null 2>&1 || fail "the original Pod ledger-api still exists"
}
kubectl get deploy ledger-api -n fin >/dev/null 2>&1 || fail "Deployment ledger-api not found in namespace fin"
rollout_ok ledger-api fin || fail "Deployment ledger-api is not fully rolled out"
want=$(live_pods ledger-api fin | sort | tr '\n' ' ')
for _ in $(seq 1 10); do
    got=$(kubectl get endpoints ledger-api -n fin -o json 2>/dev/null | jq -r '[.subsets[]?.addresses[]?.targetRef.name] | sort | .[]' | tr '\n' ' ')
    [[ -n $got && $got == "$want" ]] && break; sleep 3
done
[[ $(wc -w <<<"$want") -eq 3 && $got == "$want" ]] || fail "Service ledger-api endpoints are '$got' (expected the 3 Deployment Pods: $want)"
r=$(probe curl -s -m 5 -o /dev/null -w '%{http_code}' http://ledger-api.fin/) || fail "check pod could not run"
[[ $r == 200 ]] || fail "http://ledger-api.fin/ returns '$r' (expected 200)"

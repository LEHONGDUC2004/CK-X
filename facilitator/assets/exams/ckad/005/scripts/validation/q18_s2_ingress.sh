#!/bin/bash
. "$(dirname "$0")/_lib.sh"
n=$(kubectl get networkpolicy api-ingress -n core -o json 2>/dev/null) || fail "NetworkPolicy api-ingress was deleted"
jq -e '.spec.podSelector.matchLabels.app=="api" and ((.spec.policyTypes // ["Ingress"])|index("Ingress"))' <<<"$n" >/dev/null || fail "NetworkPolicy api-ingress no longer restricts the api Pods"
ip=$(kubectl get pods -n core -l app=api -o jsonpath='{.items[0].status.podIP}'); [[ -n $ip ]] || fail "no api Pod found"
ok=0; for _ in 1 2 3; do [[ $(kubectl exec client -n edge -- curl -s -m 5 "http://$ip:8080/" 2>/dev/null) == core-api-ok ]] && { ok=1; break; }; sleep 3; done
[[ $ok == 1 ]] || fail "client cannot reach the api Pod $ip:8080"
r=$(probe curl -s -m 4 "http://$ip:8080/"); rc=$?
[[ $rc == 2 ]] && fail "check pod could not run"
[[ $r == core-api-ok ]] && fail "Pods outside namespace edge can reach the api Pods"
exit 0

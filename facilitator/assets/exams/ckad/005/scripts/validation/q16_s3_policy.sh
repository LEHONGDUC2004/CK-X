#!/bin/bash
. "$(dirname "$0")/_lib.sh"
n=$(kubectl get networkpolicy api-allow -n storefront -o json 2>/dev/null) || fail "NetworkPolicy api-allow was deleted"
jq -e '.spec.podSelector.matchLabels.app=="api" and ((.spec.policyTypes // ["Ingress"])|index("Ingress"))' <<<"$n" >/dev/null || fail "NetworkPolicy api-allow no longer restricts the api Pods"
ip=$(kubectl get pods -n storefront -l app=api -o jsonpath='{.items[0].status.podIP}'); [[ -n $ip ]] || fail "no api Pod found"
fp=$(kubectl get pods -n storefront -l app=frontend --field-selector=status.phase=Running -o jsonpath='{.items[0].metadata.name}'); [[ -n $fp ]] || fail "no running frontend Pod found"
ok=0; for _ in 1 2 3; do [[ $(kubectl exec "$fp" -n storefront -- wget -qO- -T 5 "http://$ip:8080/items" 2>/dev/null) == items-ok ]] && { ok=1; break; }; sleep 3; done
[[ $ok == 1 ]] || fail "frontend Pod $fp cannot reach api Pod $ip:8080"
r=$(probe curl -s -m 4 "http://$ip:8080/items"); rc=$?
[[ $rc == 2 ]] && fail "check pod could not run"
[[ $r == items-ok ]] && fail "Pods outside the frontend can reach the api Pods"
r=$(PROBE_NS=storefront probe curl -s -m 4 "http://$ip:8080/items"); rc=$?
[[ $rc == 2 ]] && fail "check pod could not run"
[[ $r == items-ok ]] && fail "Pods of storefront other than the frontend can reach the api Pods"
exit 0

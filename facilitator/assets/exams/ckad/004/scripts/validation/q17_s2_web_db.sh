#!/bin/bash
. "$(dirname "$0")/_lib.sh"
# a policy of type T selects Pods app=L (empty selector or matchLabels app=L)
isolated() {
    kubectl get networkpolicy -n vault -o json | jq -e --arg t "$1" --arg l "$2" \
      'any(.items[]; ((.spec.policyTypes // ["Ingress"]) | index($t)) and ((.spec.podSelector.matchLabels // {}) as $m | $m=={} or $m.app==$l))' >/dev/null
}
isolated Egress web || fail "no NetworkPolicy restricts the egress of Pods app=web"
isolated Ingress db || fail "no NetworkPolicy restricts the ingress of Pods app=db"
for _ in 1 2 3; do
    r=$(kubectl exec web -n vault -- curl -s -m 5 http://db:5432/ 2>/dev/null)
    [[ $r == db-ok ]] && exit 0; sleep 3
done
fail "from Pod web, http://db:5432 returns '$r' (expected db-ok; does DNS work?)"

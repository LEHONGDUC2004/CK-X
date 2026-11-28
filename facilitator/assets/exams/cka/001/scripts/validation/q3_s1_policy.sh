#!/bin/bash
. "$(dirname "$0")/_lib.sh"
n=$(kubectl get networkpolicy checkout-egress -n pay -o json 2>/dev/null) || fail "NetworkPolicy checkout-egress not found in namespace pay"
jq -e '.spec.podSelector.matchLabels.app=="checkout" and ((.spec.policyTypes // [])|index("Egress"))' <<<"$n" >/dev/null || fail "checkout-egress does not restrict the egress of Pods app=checkout"
jq -e 'any(.spec.egress[]?; (.to // [])==[] and (.ports // [])==[])' <<<"$n" >/dev/null && fail "checkout-egress allows all egress"
exit 0

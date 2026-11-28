#!/bin/bash
. "$(dirname "$0")/_lib.sh"
n=$(kubectl get networkpolicy ui-egress -n web18 -o json 2>/dev/null) || fail "NetworkPolicy ui-egress was deleted"
jq -e '.spec.podSelector.matchLabels.app=="ui" and ((.spec.policyTypes // [])|index("Egress"))' <<<"$n" >/dev/null || fail "ui-egress no longer restricts the egress of ui"
jq -e 'any(.spec.egress[]?; any(.ports[]?; (.port|tostring)=="8080") and any(.to[]?; .namespaceSelector != null))' <<<"$n" >/dev/null || fail "ui-egress does not allow TCP 8080 to the store namespace"
jq -e 'any(.spec.egress[]?; (.to // [])==[] and (.ports // [])==[])' <<<"$n" >/dev/null && fail "ui-egress allows all egress"
exit 0

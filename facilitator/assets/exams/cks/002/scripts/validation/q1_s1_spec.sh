#!/bin/bash
. "$(dirname "$0")/_lib.sh"
j=$(kubectl -n prod get netpol deny-policy -o json 2>/dev/null) || fail "NetworkPolicy deny-policy missing in prod"
echo "$j" | jq -e '.spec.podSelector == {} or (.spec.podSelector.matchLabels == null and .spec.podSelector.matchExpressions == null)' >/dev/null || fail "podSelector must select all Pods"
t=$(echo "$j" | jq -r '.spec.policyTypes // [] | sort | join(",")')
[ "$t" = "Egress,Ingress" ] || fail "policyTypes=$t"
[ "$(echo "$j" | jq '.spec.ingress // [] | length')" = "0" ] || fail "ingress rules must be empty"
[ "$(echo "$j" | jq '[.spec.egress // [] | .[] | .ports // [{}] | .[] | select((.port|tostring) != "53")] | length')" = "0" ] || fail "egress allows something other than port 53"
p=$(echo "$j" | jq -r '[.spec.egress // [] | .[] | .ports // [] | .[] | (.protocol // "TCP")] | unique | join(",")')
[ "$p" = "TCP,UDP" ] || fail "DNS ports must cover UDP and TCP (found: ${p:-none})"
ok "spec ok"

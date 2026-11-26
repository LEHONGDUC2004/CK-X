#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
ok(){ echo "OK: $*"; exit 0; }
fail(){ echo "ERR: $*"; exit 1; }
j=$(kubectl -n prod get netpol deny-policy -o json 2>/dev/null) || fail "deny-policy missing"
echo "$j" | jq -e '.spec.podSelector == {} or (.spec.podSelector.matchLabels == null and .spec.podSelector.matchExpressions == null)' >/dev/null || fail "podSelector must select all pods"
t=$(echo "$j" | jq -r '.spec.policyTypes | sort | join(",")')
[ "$t" = "Egress,Ingress" ] || fail "policyTypes=$t"
[ "$(echo "$j" | jq '.spec.ingress // [] | length')" = "0" ] || fail "ingress rules must be empty"
bad=$(echo "$j" | jq '[.spec.egress[]? | .ports // [{}] | .[] | select((.port|tostring) != "53")] | length')
[ "$bad" = "0" ] && ok "spec ok" || fail "egress allows ports other than 53"

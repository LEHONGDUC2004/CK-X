#!/bin/bash
. "$(dirname "$0")/_lib.sh"
n=$(kubectl get networkpolicy default-deny -n vault -o json 2>/dev/null) || fail "NetworkPolicy default-deny not found in namespace vault"
jq -e '(.spec.podSelector.matchLabels // {})=={} and (.spec.podSelector.matchExpressions // [])==[]' <<<"$n" >/dev/null || fail "default-deny does not select every Pod (podSelector must be empty)"
jq -e '(.spec.policyTypes // []) | index("Ingress") and index("Egress")' <<<"$n" >/dev/null || fail "default-deny policyTypes are $(jq -c '.spec.policyTypes' <<<"$n") (expected Ingress and Egress)"
jq -e '((.spec.ingress // [])|length)==0 and ((.spec.egress // [])|length)==0' <<<"$n" >/dev/null || fail "default-deny allows some traffic (it must have no ingress or egress rules)"

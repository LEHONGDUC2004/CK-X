#!/bin/bash
. "$(dirname "$0")/_lib.sh"
n=$(kubectl get networkpolicy default-deny -n db4 -o json 2>/dev/null) || fail "NetworkPolicy default-deny not found in namespace db4"
jq -e '(.spec.podSelector.matchLabels // {})=={} and (.spec.podSelector.matchExpressions // [])==[] and ((.spec.policyTypes // ["Ingress"])|index("Ingress")) and ((.spec.ingress // [])|length)==0' <<<"$n" >/dev/null \
    || fail "default-deny does not select all Pods and deny all ingress"

#!/bin/bash
. "$(dirname "$0")/_lib.sh"
n=$(kubectl get networkpolicy store-ingress -n data18 -o json 2>/dev/null) || fail "NetworkPolicy store-ingress was deleted"
nl=$(kubectl get ns web18 -o json | jq -c '.metadata.labels')
pl=$(kubectl get pod ui -n web18 -o json | jq -c '.metadata.labels')
[[ $pl == '{"app":"ui"}' ]] || fail "the labels of Pod ui were changed: $pl"
jq -e --argjson nl "$nl" --argjson pl "$pl" '
  def sub($sel; $l): ($sel.matchLabels // {} | to_entries | all(.value==$l[.key])) and (($sel.matchExpressions // [])|length==0);
  any(.spec.ingress[]?.from[]?; .namespaceSelector != null and .podSelector != null and sub(.namespaceSelector; $nl) and sub(.podSelector; $pl) and ((.podSelector.matchLabels // {})|length>0))' <<<"$n" >/dev/null \
    || fail "store-ingress has no rule that selects only Pod ui in namespace web18"

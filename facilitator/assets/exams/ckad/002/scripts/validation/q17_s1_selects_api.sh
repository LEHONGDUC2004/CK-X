#!/bin/bash
. "$(dirname "$0")/_lib.sh"
np=$(kubectl get networkpolicy api-policy -n netpol -o json 2>/dev/null) || fail "NetworkPolicy api-policy not found in namespace netpol"
# podSelector -> label selector string (matchLabels and matchExpressions)
sel=$(jq -r '.spec.podSelector | [(.matchLabels // {} | to_entries[] | "\(.key)=\(.value)"),
  (.matchExpressions // [] | .[] | if .operator=="In" then "\(.key) in (\(.values|join(",")))" elif .operator=="NotIn" then "\(.key) notin (\(.values|join(",")))" elif .operator=="Exists" then .key else "!\(.key)" end)] | join(",")' <<<"$np")
[[ -n $sel ]] || fail "api-policy selects every Pod in the namespace, not only the api Pod"
pods=$(kubectl get pods -n netpol -l "$sel" -o jsonpath='{.items[*].metadata.name}')
[[ $pods == api ]] || fail "api-policy selects Pods '$pods' (expected only: api)"

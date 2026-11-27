#!/bin/bash
. "$(dirname "$0")/_lib.sh"
np=$(kubectl get networkpolicy allow-monitoring -n team-a -o json 2>/dev/null) || fail "NetworkPolicy allow-monitoring not found in namespace team-a"
sel=$(jq -r '.spec.podSelector | [(.matchLabels // {} | to_entries[] | "\(.key)=\(.value)"),
  (.matchExpressions // [] | .[] | if .operator=="In" then "\(.key) in (\(.values|join(",")))" elif .operator=="NotIn" then "\(.key) notin (\(.values|join(",")))" elif .operator=="Exists" then .key else "!\(.key)" end)] | join(",")' <<<"$np")
[[ -n $sel && $(kubectl get pods -n team-a -l "$sel" -o jsonpath='{.items[*].metadata.name}') == metrics-api ]] || fail "allow-monitoring does not apply to exactly the metrics-api Pod"
jq -e '[.spec.ingress[]?.ports[]? | "\(.protocol // "TCP")/\(.port)"] | unique == ["TCP/9090"]' <<<"$np" >/dev/null || fail "allow-monitoring must allow only TCP port 9090"

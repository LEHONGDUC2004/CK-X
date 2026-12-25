#!/bin/bash
. "$(dirname "$0")/_lib.sh"
np=$(kubectl get networkpolicy client-egress -n frontend -o json 2>/dev/null) || fail "NetworkPolicy client-egress not found in namespace frontend"
sel=$(jq '.spec.podSelector' <<<"$np" | selector_str)
[[ -n $sel && $(kubectl get pods -n frontend -l "$sel" -o jsonpath='{.items[*].metadata.name}') == client ]] || fail "client-egress does not apply to exactly the client Pod"

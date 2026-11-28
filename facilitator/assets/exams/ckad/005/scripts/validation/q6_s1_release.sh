#!/bin/bash
. "$(dirname "$0")/_lib.sh"
s=$(helm list -n team-b -o json 2>/dev/null | jq -c '.[] | select(.name=="payments")')
[[ -n $s ]] || fail "release payments not found in namespace team-b"
jq -e '.chart=="api-0.2.0" and .status=="deployed"' <<<"$s" >/dev/null || fail "release team-b/payments is $(jq -r '"\(.chart) \(.status)"' <<<"$s") (expected api-0.2.0 deployed)"
v=$(helm get values payments -n team-b -o json 2>/dev/null)
jq -e '.replicaCount==2 and .podLabels.team=="payments" and .podLabels.version=="v2"' <<<"$v" >/dev/null || fail "release payments does not have its old values plus podLabels.version=v2: $(jq -c . <<<"$v")"

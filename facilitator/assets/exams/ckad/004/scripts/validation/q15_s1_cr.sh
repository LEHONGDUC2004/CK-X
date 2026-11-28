#!/bin/bash
. "$(dirname "$0")/_lib.sh"
w=$(kubectl get widgets.shop.example.com blue-widget -n widgets -o json 2>/dev/null) || fail "Widget blue-widget not found in namespace widgets"
jq -e '.spec.color=="blue" and .spec.sizeInches==3 and .spec.ownerTeam=="team-a"' <<<"$w" >/dev/null || fail "Widget blue-widget has spec $(jq -c .spec <<<"$w")"

#!/bin/bash
. "$(dirname "$0")/_lib.sh"
s=$(helm list -n promo -o json 2>/dev/null | jq -c '.[] | select(.name=="promo")')
[[ -n $s ]] || fail "release promo not found in namespace promo"
jq -e '.status=="deployed" and .chart=="webapp-0.1.0"' <<<"$s" >/dev/null || fail "release promo is $(jq -r '"\(.chart) \(.status)"' <<<"$s")"
b=$(kubectl get configmap promo-banner -n promo -o jsonpath='{.data.banner}' 2>/dev/null)
[[ $b == "Black Friday" ]] || fail "ConfigMap promo-banner has banner '$b' (expected Black Friday)"

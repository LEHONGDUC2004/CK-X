#!/bin/bash
. "$(dirname "$0")/_lib.sh"
helm list -n team-b -o json 2>/dev/null | jq -e '.[] | select(.name=="payments" and .chart=="api-0.2.0")' >/dev/null || fail "release team-b/payments was not upgraded"
for r in team-a/api-a/api-0.2.0 team-c/web/web-0.1.0; do
    IFS=/ read -r ns n c <<<"$r"
    s=$(helm list -n $ns -o json 2>/dev/null | jq -r --arg n $n '.[] | select(.name==$n) | "\(.chart) \(.revision)"')
    [[ $s == "$c 1" ]] || fail "release $ns/$n was changed ($s)"
done

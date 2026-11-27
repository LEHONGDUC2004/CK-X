#!/bin/bash
. "$(dirname "$0")/_lib.sh"
d=$(kubectl get secret billing-db -n billing -o json 2>/dev/null) || fail "Secret billing-db not found in namespace billing"
u=$(jq -r '.data.DB_USER // empty' <<<"$d" | base64 -d); p=$(jq -r '.data.DB_PASS // empty' <<<"$d" | base64 -d)
[[ $u == billing && $p == b1ll1ng-s3cret ]] || fail "Secret billing-db has DB_USER='$u' DB_PASS='$p' (wrong values)"

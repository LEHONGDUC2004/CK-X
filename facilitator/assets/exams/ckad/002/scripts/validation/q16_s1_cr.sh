#!/bin/bash
. "$(dirname "$0")/_lib.sh"
s=$(kubectl get backups.stable.example.com nightly -n ops -o json 2>/dev/null | jq -r '.spec | "\(.schedule)|\(.retentionDays)|\(.target)"') || fail "Backup nightly not found in namespace ops"
[[ $s == '0 2 * * *|7|billing-db' ]] || fail "Backup nightly schedule|retentionDays|target = ${s:-missing} (expected: 0 2 * * *|7|billing-db)"

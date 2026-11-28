#!/bin/bash
. "$(dirname "$0")/_lib.sh"
b=$(kubectl get backups.ops.example.com daily -n backups6 -o json 2>/dev/null) || fail "Backup daily not found in namespace backups6"
jq -e '.spec.schedule=="0 3 * * *" and .spec.retentionDays==7' <<<"$b" >/dev/null || fail "Backup daily has spec $(jq -c .spec <<<"$b")"

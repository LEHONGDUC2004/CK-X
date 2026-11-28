#!/bin/bash
. "$(dirname "$0")/_lib.sh"
c=$(kubectl get crd backups.ops.example.com -o json 2>/dev/null) || fail "CRD backups.ops.example.com not found"
jq -e '[.spec.versions[] | select(.name=="v1") | .additionalPrinterColumns[]? | "\(.name)=\(.jsonPath)"] | index("Schedule=.spec.schedule") and index("Retention=.spec.retentionDays")' <<<"$c" >/dev/null \
    || fail "v1 has no printer columns Schedule (.spec.schedule) and Retention (.spec.retentionDays)"

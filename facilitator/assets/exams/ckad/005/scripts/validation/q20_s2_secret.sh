#!/bin/bash
. "$(dirname "$0")/_lib.sh"
j=$(kubectl get job nightly-report -n reports -o json 2>/dev/null) || fail "Job nightly-report not found in namespace reports"
jq -e 'any(.spec.template.spec.containers[0].env[]?; .name=="TOKEN" and .valueFrom.secretKeyRef.name=="report-creds" and .valueFrom.secretKeyRef.key=="token")' <<<"$j" >/dev/null \
    || fail "TOKEN does not come from key token of Secret report-creds"
[[ $(kubectl get secret report-creds -n reports -o jsonpath='{.data.token}' | base64 -d) == abc123 ]] || fail "Secret report-creds was changed"

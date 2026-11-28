#!/bin/bash
. "$(dirname "$0")/_lib.sh"
kubectl get job nightly-report -n reports >/dev/null 2>&1 || fail "Job nightly-report not found in namespace reports"
kubectl wait --for=condition=complete job/nightly-report -n reports --timeout=60s >/dev/null 2>&1 || fail "Job nightly-report did not complete"
kubectl logs job/nightly-report -n reports 2>/dev/null | grep -q 'report for abc123' || fail "Job nightly-report did not write the report with the token"
[[ $(kubectl get pvc report-data -n reports -o jsonpath='{.status.phase}') == Bound ]] || fail "PVC report-data is not Bound"
v=$(kubectl get job nightly-report -n reports -o json | jq -r '.spec.template.spec.volumes[]? | select(.persistentVolumeClaim.claimName=="report-data") | .name')
[[ -n $v ]] || fail "Job nightly-report does not use PVC report-data"

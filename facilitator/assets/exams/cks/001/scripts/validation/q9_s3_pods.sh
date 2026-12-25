#!/bin/bash
. "$(dirname "$0")/_lib.sh"
rollout_ok report-gen reports || fail "report-gen not rolled out"
rollout_ok report-ui reports || fail "report-ui not rolled out"
sa=$(kubectl -n reports get deploy report-gen -o jsonpath='{.spec.template.spec.serviceAccountName}')
[[ $sa == reporter ]] || fail "report-gen no longer uses ServiceAccount reporter ($sa)"
bad=$(kubectl -n reports get pods -o json | jq -r '.items[] | select(.metadata.deletionTimestamp==null) | select(([.spec.volumes[]? | select(.projected != null and (.projected.sources|map(has("serviceAccountToken"))|any))] | length) > 0) | .metadata.name')
[[ -z $bad ]] || fail "Pods still mount a ServiceAccount token: $bad"
exit 0

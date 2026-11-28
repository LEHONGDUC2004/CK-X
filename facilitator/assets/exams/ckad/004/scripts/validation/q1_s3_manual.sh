#!/bin/bash
. "$(dirname "$0")/_lib.sh"
j=$(kubectl get job cleanup-now -n ops -o json 2>/dev/null) || fail "Job cleanup-now not found in namespace ops"
jq -e '.metadata.annotations["cronjob.kubernetes.io/instantiate"]=="manual" or any(.metadata.ownerReferences[]?; .kind=="CronJob" and .name=="cleanup")' <<<"$j" >/dev/null \
    || fail "Job cleanup-now was not created from CronJob cleanup (use kubectl create job --from=cronjob/cleanup)"
kubectl wait --for=condition=complete job/cleanup-now -n ops --timeout=60s >/dev/null 2>&1 || fail "Job cleanup-now did not complete"
kubectl logs job/cleanup-now -n ops 2>/dev/null | grep -q 'cleanup done' || fail "Job cleanup-now did not print 'cleanup done'"

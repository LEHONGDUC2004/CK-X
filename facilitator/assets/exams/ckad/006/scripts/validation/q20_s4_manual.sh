#!/bin/bash
. "$(dirname "$0")/_lib.sh"
j=$(kubectl get job audit-manual -n audit -o json 2>/dev/null) || fail "Job audit-manual not found in namespace audit"
jq -e '.metadata.annotations["cronjob.kubernetes.io/instantiate"]=="manual" or any(.metadata.ownerReferences[]?; .kind=="CronJob" and .name=="audit")' <<<"$j" >/dev/null || fail "Job audit-manual was not created from CronJob audit"
kubectl wait --for=condition=complete job/audit-manual -n audit --timeout=60s >/dev/null 2>&1 || fail "Job audit-manual did not succeed"
kubectl logs job/audit-manual -n audit 2>/dev/null | grep -q 'listed pods' || fail "Job audit-manual did not list the Pods"

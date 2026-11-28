#!/bin/bash
. "$(dirname "$0")/_lib.sh"
j=$(kubectl get job rotate-now -n rotate -o json 2>/dev/null) || fail "Job rotate-now not found in namespace rotate"
jq -e '.metadata.annotations["cronjob.kubernetes.io/instantiate"]=="manual" or any(.metadata.ownerReferences[]?; .kind=="CronJob" and .name=="rotate")' <<<"$j" >/dev/null || fail "Job rotate-now was not created from CronJob rotate"
kubectl wait --for=condition=complete job/rotate-now -n rotate --timeout=90s >/dev/null 2>&1 || fail "Job rotate-now did not complete"
[[ $(kubectl get job rotate-now -n rotate -o jsonpath='{.status.succeeded}') == 4 ]] || fail "Job rotate-now did not run 4 Pods to completion"

#!/bin/bash
. "$(dirname "$0")/_lib.sh"
kubectl get sa reporter -n audit >/dev/null 2>&1 || fail "ServiceAccount reporter not found in namespace audit"
[[ $(kubectl auth can-i list pods -n audit --as=system:serviceaccount:audit:reporter 2>/dev/null) == yes ]] || fail "reporter cannot list Pods in audit"
[[ $(kubectl get cronjob audit -n audit -o jsonpath='{.spec.jobTemplate.spec.template.spec.serviceAccountName}') == reporter ]] || fail "CronJob audit does not run as ServiceAccount reporter"

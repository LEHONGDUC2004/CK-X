#!/bin/bash
. "$(dirname "$0")/_lib.sh"
kubectl get sa reporter -n reports >/dev/null 2>&1 || fail "ServiceAccount reporter not found in namespace reports"
sa=$(kubectl get deploy reporter -n reports -o jsonpath='{.spec.template.spec.serviceAccountName}' 2>/dev/null)
[[ $sa == reporter ]] || fail "Deployment reporter uses ServiceAccount '${sa:-default}'"
rollout_ok reporter reports || fail "Deployment reporter rollout is not complete"

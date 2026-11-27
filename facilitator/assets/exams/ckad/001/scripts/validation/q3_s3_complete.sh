#!/bin/bash
. "$(dirname "$0")/_lib.sh"
kubectl get job crunch -n batch >/dev/null 2>&1 || fail "Job crunch not found in namespace batch"
kubectl wait --for=condition=Complete job/crunch -n batch --timeout=60s >/dev/null 2>&1 || fail "Job crunch did not complete"
[[ $(kubectl get job crunch -n batch -o jsonpath='{.status.succeeded}') == 6 ]] || fail "Job crunch did not finish 6 successful Pods"

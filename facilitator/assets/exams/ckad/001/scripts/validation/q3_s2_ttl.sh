#!/bin/bash
. "$(dirname "$0")/_lib.sh"
t=$(kubectl get job crunch -n batch -o jsonpath='{.spec.ttlSecondsAfterFinished}' 2>/dev/null) || fail "Job crunch not found in namespace batch"
[[ $t == 86400 ]] || fail "Job crunch ttlSecondsAfterFinished = ${t:-unset} (expected: 86400)"
[[ -s /opt/course/3/job.yaml ]] && [[ $(kubectl create --dry-run=client -f /opt/course/3/job.yaml -o jsonpath='{.kind}/{.metadata.name}' 2>/dev/null) == Job/crunch ]] || fail "/opt/course/3/job.yaml does not hold Job crunch"

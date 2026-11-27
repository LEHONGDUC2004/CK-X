#!/bin/bash
. "$(dirname "$0")/_lib.sh"
s=$(kubectl get deploy uploader -n uploads -o json 2>/dev/null | jq -r -f "$(dirname "$0")/q15_sc.jq") || fail "Deployment uploader not found in namespace uploads"
[[ ${s##*|} == 3000 ]] || fail "Pod fsGroup = ${s##*|} (expected: 3000)"
rollout_ok uploader uploads || fail "Deployment uploader rollout is not complete"
[[ $(kubectl exec "$(live_pods uploader uploads | head -1)" -n uploads -- stat -c %g /data 2>/dev/null) == 3000 ]] || fail "/data in the Pod is not owned by group 3000"

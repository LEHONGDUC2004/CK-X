#!/bin/bash
. "$(dirname "$0")/_lib.sh"
kubectl get deploy uploader -n uploads >/dev/null 2>&1 || fail "Deployment uploader not found in namespace uploads"
rollout_ok uploader uploads || fail "Deployment uploader rollout is not complete"
[[ $(kubectl exec "$(live_pods uploader uploads | head -1)" -n uploads -- stat -c %u /data/upload.txt 2>/dev/null) == 2000 ]] || fail "/data/upload.txt was not written by uid 2000"

#!/bin/bash
. "$(dirname "$0")/_lib.sh"
kubectl get pod archiver -n archive >/dev/null 2>&1 || fail "Pod archiver not found in namespace archive"
pod_ready archiver archive || fail "Pod archiver is not running"
c=$(kubectl get pod archiver -n archive -o json | jq -r '.spec.volumes[]? | select(.persistentVolumeClaim.claimName=="archive-pvc") | .name')
[[ -n $c ]] || fail "Pod archiver does not use PVC archive-pvc"
kubectl exec archiver -n archive -- test -s /archive/created.txt 2>/dev/null || fail "/archive/created.txt was not written in Pod archiver"

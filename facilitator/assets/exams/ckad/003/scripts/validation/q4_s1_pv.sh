#!/bin/bash
. "$(dirname "$0")/_lib.sh"
s=$(kubectl get pv archive-pv -o json 2>/dev/null | jq -r '.spec | "\(.capacity.storage)|\(.accessModes|join(","))|\(.storageClassName)|\(.hostPath.path)|\(.persistentVolumeReclaimPolicy)"') || fail "PersistentVolume archive-pv not found"
[[ $s == '200Mi|ReadWriteOnce|manual|/mnt/archive|Retain' ]] || fail "PV archive-pv capacity|modes|class|path|reclaim = $s (expected: 200Mi|ReadWriteOnce|manual|/mnt/archive|Retain)"

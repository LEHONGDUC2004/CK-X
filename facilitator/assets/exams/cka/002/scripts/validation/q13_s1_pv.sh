#!/bin/bash
. "$(dirname "$0")/_lib.sh"
p=$(kubectl get pv archive-pv -o json 2>/dev/null) || fail "PersistentVolume archive-pv not found"
[[ $(jq -r .metadata.uid <<<"$p") == "$(cat /var/lib/ckx/q13.uid 2>/dev/null)" ]] || fail "archive-pv was deleted and recreated"
jq -e '.spec.persistentVolumeReclaimPolicy=="Retain" and .status.phase!="Released"' <<<"$p" >/dev/null || fail "archive-pv is $(jq -r '"\(.status.phase) \(.spec.persistentVolumeReclaimPolicy)"' <<<"$p")"

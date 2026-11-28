#!/bin/bash
. "$(dirname "$0")/_lib.sh"
pv=$(tr -d ' \n\r' < /opt/course/4/pv.txt 2>/dev/null)
p=$(kubectl get pv "$pv" -o json 2>/dev/null) || fail "no PersistentVolume named in /opt/course/4/pv.txt"
jq -e '.spec.claimRef.name=="reports"' <<<"$p" >/dev/null || fail "PV $pv was not the volume of PVC reports"
path=$(jq -r '.spec.hostPath.path // .spec.local.path' <<<"$p")
node=$(jq -r '.spec.nodeAffinity.required.nodeSelectorTerms[0].matchExpressions[0].values[0]' <<<"$p")
[[ $(node-exec "$node" "cat $path/file.txt" 2>/dev/null) == kept ]] || fail "$path/file.txt on $node does not hold 'kept'"

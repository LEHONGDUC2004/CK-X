#!/bin/bash
. "$(dirname "$0")/_lib.sh"
spec=$(kubectl get deploy catalog -n catalog -o json 2>/dev/null) || fail "Deployment catalog not found in namespace catalog"
s=$(jq -r '.spec.template.spec as $p | [$p.volumes[]? | select(.persistentVolumeClaim.claimName=="catalog-data") | .name] as $v
  | [$p.initContainers[]? | select(.name=="seed")][0] as $c
  | if $c == null then "missing" else "\($c.image)|\([$c.volumeMounts[]? | select((.mountPath|rtrimstr("/"))=="/data") | .name as $m | select(any($v[]; . == $m))] | length)" end' <<<"$spec")
[[ $s == missing ]] && fail "No initContainer named seed in Deployment catalog"
[[ ${s%|*} == busybox:1.36 ]] || fail "initContainer seed uses image ${s%|*} (expected: busybox:1.36)"
[[ ${s#*|} -ge 1 ]] || fail "initContainer seed does not mount PVC catalog-data at /data"

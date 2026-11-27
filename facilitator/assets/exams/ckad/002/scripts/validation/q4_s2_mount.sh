#!/bin/bash
. "$(dirname "$0")/_lib.sh"
spec=$(kubectl get deploy catalog -n catalog -o json 2>/dev/null) || fail "Deployment catalog not found in namespace catalog"
n=$(jq '.spec.template.spec as $p | [$p.volumes[]? | select(.persistentVolumeClaim.claimName=="catalog-data") | .name] as $v
  | [$p.containers[] | select(.name=="web") | .volumeMounts[]? | select((.mountPath|rtrimstr("/"))=="/usr/share/nginx/html") | .name as $m | select(any($v[]; . == $m))] | length' <<<"$spec")
[[ $n -ge 1 ]] || fail "Container web does not mount PVC catalog-data at /usr/share/nginx/html"

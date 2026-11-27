#!/bin/bash
. "$(dirname "$0")/_lib.sh"
d=$(kubectl get deploy billing -n billing -o json 2>/dev/null) || fail "Deployment billing not found in namespace billing"
n=$(jq '.spec.template.spec as $p | [$p.volumes[]? | select(.configMap.name=="billing-config") | .name] as $v
  | [$p.containers[] | select(.name=="app") | .volumeMounts[]? | select((.mountPath|rtrimstr("/"))=="/etc/app") | .name as $m | select(any($v[]; . == $m))] | length' <<<"$d")
[[ $n -ge 1 ]] || fail "Container app does not mount ConfigMap billing-config at /etc/app"

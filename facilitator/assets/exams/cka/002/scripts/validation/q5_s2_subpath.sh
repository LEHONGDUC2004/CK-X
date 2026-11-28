#!/bin/bash
. "$(dirname "$0")/_lib.sh"
d=$(kubectl get deploy logger -n logs5 -o json 2>/dev/null) || fail "Deployment logger not found in namespace logs5"
jq -e '.spec.template.spec as $p | [$p.volumes[]? | select(.persistentVolumeClaim.claimName=="logs-pvc") | .name] as $v
  | any($p.containers[].volumeMounts[]?; (.mountPath|rtrimstr("/"))=="/var/log/app" and .subPath=="app" and (.name as $n | $v | index($n)))' <<<"$d" >/dev/null || fail "logger does not mount sub-directory app of logs-pvc at /var/log/app"
rollout_ok logger logs5 || fail "Deployment logger is not running"
pv=$(kubectl get pvc logs-pvc -n logs5 -o jsonpath='{.spec.volumeName}'); p=$(kubectl get pv $pv -o json)
path=$(jq -r '.spec.hostPath.path // .spec.local.path' <<<"$p"); node=$(jq -r '.spec.nodeAffinity.required.nodeSelectorTerms[0].matchExpressions[0].values[0]' <<<"$p")
sleep 6
[[ $(node-exec "$node" "grep -c :  $path/app/app.log 2>/dev/null") -ge 1 ]] || fail "no date lines in app/app.log of the volume on $node"

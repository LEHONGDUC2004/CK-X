#!/bin/bash
. "$(dirname "$0")/_lib.sh"
d=$(kubectl get deploy portal -n portal -o json 2>/dev/null) || fail "Deployment portal not found in namespace portal"
n=$(jq '.spec.template.spec as $p | [$p.volumes[]? | select(.projected != null)
  | select(any(.projected.sources[]; .configMap.name=="portal-config") and any(.projected.sources[]; .secret.name=="portal-creds")) | .name] as $v
  | [$p.containers[0].volumeMounts[]? | select((.mountPath|rtrimstr("/"))=="/etc/portal") | .name as $m | select(any($v[]; .==$m))] | length' <<<"$d")
[[ $n -ge 1 ]] || fail "No single projected volume with portal-config and portal-creds mounted at /etc/portal"

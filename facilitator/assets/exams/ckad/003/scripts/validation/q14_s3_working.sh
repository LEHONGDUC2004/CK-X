#!/bin/bash
. "$(dirname "$0")/_lib.sh"
d=$(kubectl get deploy heartbeat -n hardened -o json 2>/dev/null) || fail "Deployment heartbeat not found in namespace hardened"
jq -e '.spec.template.spec as $p | [$p.volumes[]? | select(.emptyDir != null) | .name] as $v | any($p.containers[0].volumeMounts[]?; (.mountPath|rtrimstr("/"))=="/tmp" and (.name as $m | any($v[]; .==$m)))' <<<"$d" >/dev/null || fail "heartbeat has no emptyDir mounted at /tmp"
rollout_ok heartbeat hardened || fail "Deployment heartbeat is not running"
p=$(live_pods heartbeat hardened | head -1)
sleep 6
age=$(kubectl exec "$p" -n hardened -- sh -c 'echo $(( $(date +%s) - $(stat -c %Y /tmp/heartbeat) ))' 2>/dev/null)
[[ -n $age && $age -le 15 ]] || fail "heartbeat does not keep writing /tmp/heartbeat"

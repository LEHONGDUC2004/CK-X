#!/bin/bash
. "$(dirname "$0")/_lib.sh"
d=$(kubectl get deploy billing -n billing -o json 2>/dev/null) || fail "Deployment billing not found in namespace billing"
n=$(jq '.spec.template.spec as $p | [$p.volumes[]? | select(.configMap.name=="billing-config") | .name] as $v
  | [$p.containers[] | select(.name=="app") | .volumeMounts[]? | select((.mountPath|rtrimstr("/"))=="/etc/app") | .name as $m | select(any($v[]; . == $m))] | length' <<<"$d")
[[ $n -ge 1 ]] || fail "Container app does not mount ConfigMap billing-config at /etc/app"
rollout_ok billing billing || fail "Deployment billing rollout is not complete"
kubectl exec "$(live_pods billing billing | head -1)" -n billing -c app -- cat /etc/app/app.properties 2>/dev/null | grep -qx 'currency=EUR' || fail "/etc/app/app.properties in the running Pod does not hold the config"

#!/bin/bash
. "$(dirname "$0")/_lib.sh"
d=$(kubectl get deploy billing -n billing -o json 2>/dev/null) || fail "Deployment billing not found in namespace billing"
n=$(jq '.spec.template.spec as $p | [$p.volumes[]? | select(.secret.secretName=="billing-db") | .name] as $v
  | [$p.containers[] | select(.name=="app") | .volumeMounts[]? | select((.mountPath|rtrimstr("/"))=="/etc/db") | .name as $m | select(any($v[]; . == $m))] | length' <<<"$d")
[[ $n -ge 1 ]] || fail "Container app does not mount Secret billing-db at /etc/db"
rollout_ok billing billing || fail "Deployment billing rollout is not complete"
[[ $(kubectl exec "$(live_pods billing billing | head -1)" -n billing -c app -- cat /etc/db/DB_USER 2>/dev/null) == billing ]] || fail "/etc/db/DB_USER in the running Pod is not 'billing'"

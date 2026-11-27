#!/bin/bash
. "$(dirname "$0")/_lib.sh"
kubectl get deploy billing -n billing >/dev/null 2>&1 || fail "Deployment billing not found in namespace billing"
rollout_ok billing billing || fail "Deployment billing rollout is not complete"
p=$(live_pods billing billing | head -1)
x() { kubectl exec "$p" -n billing -c app -- sh -c "$1" 2>/dev/null; }
x 'cat /etc/app/app.properties' | grep -qx 'currency=EUR' || fail "/etc/app/app.properties in the Pod does not hold the config"
[[ $(x 'cat /etc/db/DB_USER') == billing ]] || fail "/etc/db/DB_USER in the Pod is not 'billing'"
[[ $(x 'printenv DB_PASS') == b1ll1ng-s3cret ]] || fail "Env DB_PASS in the Pod has the wrong value"

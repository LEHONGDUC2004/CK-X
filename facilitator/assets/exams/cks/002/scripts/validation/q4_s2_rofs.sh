#!/bin/bash
. "$(dirname "$0")/_lib.sh"
rollout_ok lamp-deployment lamp || fail "rollout not complete"
kubectl -n lamp get deploy lamp-deployment -o json | jq -e '.spec.template.spec.containers[0].securityContext.readOnlyRootFilesystem == true' >/dev/null || fail "readOnlyRootFilesystem is not true"
p=$(live_pod lamp-deployment lamp)
kubectl -n lamp exec "$p" -- sh -c 'touch /ckx-probe' >/dev/null 2>&1 && fail "root filesystem is writable"
ok "root filesystem is read-only"

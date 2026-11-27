#!/bin/bash
. "$(dirname "$0")/_lib.sh"
kubectl get deploy slowstart -n startup >/dev/null 2>&1 || fail "Deployment slowstart not found in namespace startup"
kubectl get deploy slowstart -n startup -o json | jq -e '.spec.template.spec.containers[] | select(.name=="app") | .startupProbe' >/dev/null || fail "Container app has no startupProbe"
[[ $(kubectl get deploy slowstart -n startup -o json | jq -cS '.spec.template.spec.containers[0].livenessProbe') == "$(cat /var/lib/ckx/q9-liveness.json)" ]] || fail "The liveness probe was changed (it must stay as it is)"

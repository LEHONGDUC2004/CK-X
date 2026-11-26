#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
ok(){ echo "OK: $*"; exit 0; }
fail(){ echo "ERR: $*"; exit 1; }
j=$(kubectl -n security get pod secret-pod -o json 2>/dev/null) || fail "pod missing"
v=$(echo "$j" | jq -r '.spec.volumes[] | select(.secret.secretName=="app-secret") | .name' | head -1)
[ -n "$v" ] || fail "no volume from app-secret"
echo "$j" | jq -e --arg v "$v" '.spec.containers[0].volumeMounts[] | select(.name==$v and .mountPath=="/etc/app-secret" and .readOnly==true)' >/dev/null || fail "not mounted read-only at /etc/app-secret"
[ "$(kubectl -n security exec secret-pod -- cat /etc/app-secret/username 2>/dev/null)" = "appuser" ] && ok "mounted" || fail "secret content not visible in pod"

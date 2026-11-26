#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
ok(){ echo "OK: $*"; exit 0; }
fail(){ echo "ERR: $*"; exit 1; }
j=$(kubectl get deploy synergy-leverager -o json 2>/dev/null) || fail "deployment missing"
c=$(echo "$j" | jq -c '[(.spec.template.spec.containers // [])[], ((.spec.template.spec.initContainers // [])[] | select(.restartPolicy=="Always"))] | map(select(.name=="sidecar")) | .[0]')
[ "$c" != "null" ] || fail "no container named sidecar"
[ "$(echo "$c" | jq -r .image)" = "busybox:stable" ] || fail "image is not busybox:stable"
echo "$c" | jq -r '((.command // []) + (.args // [])) | join(" ")' | grep -q 'tail -n+1 -f /var/log/synergy-leverager.log' && ok "sidecar ok" || fail "sidecar command wrong"

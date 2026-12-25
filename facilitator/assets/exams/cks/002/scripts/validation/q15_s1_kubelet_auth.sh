#!/bin/bash
. "$(dirname "$0")/_lib.sh"
wait_api || fail "API server not ready"
j=$(kubectl get --raw /api/v1/nodes/cluster2-worker/proxy/configz 2>/dev/null) || fail "cannot read kubelet configz of cluster2-worker"
a=$(echo "$j" | jq -r '.kubeletconfig.authentication.anonymous.enabled')
m=$(echo "$j" | jq -r '.kubeletconfig.authorization.mode')
[ "$a" = "false" ] && [ "$m" = "Webhook" ] || fail "anonymous=$a authorization=$m"
ip=$(kubectl get node cluster2-worker -o jsonpath='{.status.addresses[?(@.type=="InternalIP")].address}')
c=$(node-exec cluster2-control-plane "curl -sk -o /dev/null -w '%{http_code}' https://$ip:10250/pods")
[ "$c" = "401" ] && ok "kubelet hardened" || fail "anonymous kubelet request returned $c"

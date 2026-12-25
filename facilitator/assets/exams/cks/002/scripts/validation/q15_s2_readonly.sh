#!/bin/bash
. "$(dirname "$0")/_lib.sh"
wait_api || fail "API server not ready"
j=$(kubectl get --raw /api/v1/nodes/cluster2-worker/proxy/configz 2>/dev/null) || fail "cannot read kubelet configz of cluster2-worker"
p=$(echo "$j" | jq -r '.kubeletconfig.readOnlyPort // 0')
[ "$p" = "0" ] && ok "readOnlyPort 0" || fail "readOnlyPort=$p"

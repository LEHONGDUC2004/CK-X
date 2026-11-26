#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
ok(){ echo "OK: $*"; exit 0; }
fail(){ echo "ERR: $*"; exit 1; }
j=$(kubectl get --raw /api/v1/nodes/cluster2-worker/proxy/configz 2>/dev/null) || fail "cannot read kubelet configz"
p=$(echo "$j" | jq -r '.kubeletconfig.readOnlyPort // 0')
[ "$p" = "0" ] && ok "readOnlyPort 0" || fail "readOnlyPort=$p"

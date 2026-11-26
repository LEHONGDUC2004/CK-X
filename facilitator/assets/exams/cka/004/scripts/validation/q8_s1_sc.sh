#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
ok(){ echo "OK: $*"; exit 0; }
fail(){ echo "ERR: $*"; exit 1; }
v=$(kubectl get sc local-fast -o jsonpath='{.provisioner}/{.volumeBindingMode}/{.reclaimPolicy}' 2>/dev/null)
[ "$v" = "rancher.io/local-path/WaitForFirstConsumer/Delete" ] && ok "$v" || fail "local-fast=$v"

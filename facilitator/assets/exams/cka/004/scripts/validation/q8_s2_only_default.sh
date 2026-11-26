#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
ok(){ echo "OK: $*"; exit 0; }
fail(){ echo "ERR: $*"; exit 1; }
v=$(kubectl get sc local-fast -o jsonpath='{.metadata.annotations.storageclass\.kubernetes\.io/is-default-class}' 2>/dev/null)
[ "$v" = "true" ] || fail "local-fast is-default-class=$v"
kubectl get sc standard >/dev/null 2>&1 || fail "StorageClass standard was deleted"
n=$(kubectl get sc -o json | jq '[.items[] | select(.metadata.annotations["storageclass.kubernetes.io/is-default-class"]=="true")] | length')
[ "$n" = "1" ] && ok "local-fast is the only default" || fail "$n default StorageClasses"

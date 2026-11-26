#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
ok(){ echo "OK: $*"; exit 0; }
fail(){ echo "ERR: $*"; exit 1; }
node-exec cluster2-control-plane "grep -q -- '    - --client-cert-auth=true' /etc/kubernetes/manifests/etcd.yaml" || fail "etcd --client-cert-auth not true"
kubectl get --raw /readyz/etcd >/dev/null 2>&1 && ok "etcd ok" || fail "etcd not healthy"

#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
ok(){ echo "OK: $*"; exit 0; }
fail(){ echo "ERR: $*"; exit 1; }
names=$(kubectl -n confidential get secrets -o jsonpath='{.items[*].metadata.name}' 2>/dev/null)
[ -n "$names" ] || fail "cannot list secrets"
out=$(node-exec cluster2-control-plane "
  for n in $names; do
    p=\$(ETCDCTL_API=3 etcdctl --endpoints=https://127.0.0.1:2379 --cacert=/etc/kubernetes/pki/etcd/ca.crt --cert=/etc/kubernetes/pki/etcd/server.crt --key=/etc/kubernetes/pki/etcd/server.key get /registry/secrets/confidential/\$n --print-value-only 2>/dev/null | head -c 23)
    [ \"\$p\" = 'k8s:enc:aescbc:v1:key1:' ] || { echo \"\$n not encrypted\"; exit 1; }
  done; echo ok")
[ "$out" = "ok" ] && ok "all encrypted" || fail "$out"

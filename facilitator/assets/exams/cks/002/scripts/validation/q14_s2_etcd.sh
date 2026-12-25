#!/bin/bash
. "$(dirname "$0")/_lib.sh"
wait_api || fail "API server not ready"
names=$(kubectl -n confidential get secrets -o jsonpath='{.items[*].metadata.name}' 2>/dev/null)
[ -n "$names" ] || fail "cannot list Secrets in confidential"
[ "$(echo $names | wc -w | tr -d ' ')" = "3" ] || fail "expected the 3 original Secrets, found: $names"
out=$(node-exec cluster2-control-plane "
  for n in $names; do
    p=\$(ETCDCTL_API=3 etcdctl --endpoints=https://127.0.0.1:2379 --cacert=/etc/kubernetes/pki/etcd/ca.crt --cert=/etc/kubernetes/pki/etcd/server.crt --key=/etc/kubernetes/pki/etcd/server.key get /registry/secrets/confidential/\$n --print-value-only 2>/dev/null | head -c 23)
    [ \"\$p\" = 'k8s:enc:aescbc:v1:key1:' ] || { echo \"\$n not encrypted\"; exit 1; }
  done; echo ok")
[ "$out" = "ok" ] && ok "all Secrets encrypted with aescbc key1" || fail "$out"

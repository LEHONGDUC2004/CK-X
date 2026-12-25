#!/bin/bash
. "$(dirname "$0")/_lib.sh"
node-exec cluster2-control-plane "grep -q -- '- --client-cert-auth=true' /etc/kubernetes/manifests/etcd.yaml" || fail "etcd --client-cert-auth is not true"
wait_api || fail "API server not ready"
kubectl get --raw /readyz/etcd >/dev/null 2>&1 || fail "etcd not healthy"
node-exec cluster2-control-plane "curl -sk --max-time 5 -o /dev/null https://127.0.0.1:2379/version" && fail "etcd still answers clients without a client certificate"
ok "etcd requires client certificates and is healthy"

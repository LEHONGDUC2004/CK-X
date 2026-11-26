#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
ok(){ echo "OK: $*"; exit 0; }
fail(){ echo "ERR: $*"; exit 1; }
ip=$(kubectl -n nginx-static get svc nginx-static -o jsonpath='{.spec.clusterIP}' 2>/dev/null)
[ -n "$ip" ] || fail "service missing"
kubectl -n nginx-static rollout status deploy/nginx-static --timeout=60s >/dev/null 2>&1 || fail "rollout not complete"
for i in 1 2 3 4; do
  node-exec cluster1-worker "curl -sk --tls-max 1.2 --max-time 5 https://$ip/" | grep -q 'nginx-static ok' || fail "TLS 1.2 handshake failed (attempt $i)"
done
ok "TLS 1.2 accepted"

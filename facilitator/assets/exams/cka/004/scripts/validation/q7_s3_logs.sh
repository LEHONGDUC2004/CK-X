#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
ok(){ echo "OK: $*"; exit 0; }
fail(){ echo "ERR: $*"; exit 1; }
kubectl rollout status deploy/synergy-leverager --timeout=60s >/dev/null 2>&1 || fail "rollout not complete"
kubectl logs deploy/synergy-leverager -c sidecar --tail=20 2>/dev/null | grep -q 'synergy event' && ok "logs visible" || fail "no log lines from sidecar"

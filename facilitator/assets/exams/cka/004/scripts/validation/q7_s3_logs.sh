#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
ok(){ echo "OK: $*"; exit 0; }
fail(){ echo "ERR: $*"; exit 1; }
kubectl rollout status deploy/synergy-leverager --timeout=60s >/dev/null 2>&1 || fail "rollout not complete"
# the old Pod (30s grace period) or a sidecar that started before the file existed may answer first
for _ in $(seq 1 15); do kubectl logs deploy/synergy-leverager -c sidecar --tail=20 2>/dev/null | grep -q 'synergy event' && ok "logs visible"; sleep 3; done
fail "no log lines from sidecar"

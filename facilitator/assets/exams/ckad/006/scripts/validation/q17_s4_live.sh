#!/bin/bash
. "$(dirname "$0")/_lib.sh"
(cd /opt/course/17/base 2>/dev/null && sha256sum -c --quiet /var/lib/ckx/q17-base.sha >/dev/null 2>&1) || fail "the base in /opt/course/17/base was changed"
d=$(kubectl get deploy ledger -n ledger-prod -o json 2>/dev/null) || fail "Deployment ledger not found in namespace ledger-prod"
jq -e '.spec.replicas==3 and .spec.template.spec.containers[0].image=="nginx:1.26-alpine"' <<<"$d" >/dev/null || fail "ledger in ledger-prod does not run 3 replicas of nginx:1.26-alpine"
rollout_ok ledger ledger-prod || fail "Deployment ledger is not fully rolled out"
p=$(live_pods ledger ledger-prod | head -1)
kubectl exec "$p" -n ledger-prod -- cat /etc/ledger/app.properties 2>/dev/null | grep -q 'db.pool=10' || fail "/etc/ledger/app.properties in Pod $p does not hold the overlay file"

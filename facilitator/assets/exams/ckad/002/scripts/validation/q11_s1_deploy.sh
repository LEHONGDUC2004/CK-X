#!/bin/bash
. "$(dirname "$0")/_lib.sh"
kubectl get deploy ledger -n ledger >/dev/null 2>&1 || fail "Deployment ledger not found in namespace ledger"
rollout_ok ledger ledger || fail "Deployment ledger is not ready"

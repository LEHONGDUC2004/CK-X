#!/bin/bash
. "$(dirname "$0")/_lib.sh"
rollout_ok billing billing || fail "rollout of billing is not complete"
pods=$(kubectl -n billing get pods -l app=billing -o json | jq -r '.items[] | select(.metadata.deletionTimestamp == null) | .metadata.name')
[[ -n $pods ]] || fail "no billing Pods"
for p in $pods; do
  v=$(kubectl -n billing exec "$p" -- cat /etc/billing/password 2>&1)
  [[ $v == "N3w-Pass-2026" ]] || fail "$p: /etc/billing/password = '$v'"
done
exit 0

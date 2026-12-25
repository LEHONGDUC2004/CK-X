#!/bin/bash
. "$(dirname "$0")/_lib.sh"
pods=$(kubectl -n billing get pods -l app=billing -o json | jq -r '.items[] | select(.metadata.deletionTimestamp == null) | .metadata.name')
[[ -n $pods ]] || fail "no billing Pods"
for p in $pods; do
  m=$(kubectl -n billing exec "$p" -- stat -L -c %a /etc/billing/password 2>&1)
  [[ $m == 400 ]] || fail "$p: mode of /etc/billing/password is '$m'"
  e=$(kubectl -n billing exec "$p" -- sh -c 'printenv DB_PASSWORD || true' 2>&1)
  [[ -z $e ]] || fail "$p: DB_PASSWORD is still in the environment"
done
exit 0

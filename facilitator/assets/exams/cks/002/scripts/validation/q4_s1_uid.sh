#!/bin/bash
. "$(dirname "$0")/_lib.sh"
rollout_ok lamp-deployment lamp || fail "rollout not complete (both replicas must be Running)"
for p in $(kubectl -n lamp get pods -l app=lamp -o json | jq -r '.items[] | select(.metadata.deletionTimestamp == null) | .metadata.name'); do
  u=$(kubectl -n lamp exec "$p" -- id -u 2>/dev/null)
  [ "$u" = "20000" ] || fail "Pod $p runs as uid ${u:-?}"
done
ok "all Pods run as uid 20000"

#!/bin/bash
. "$(dirname "$0")/_lib.sh"
rollout_ok stats-monitor monitoring || fail "rollout of stats-monitor not complete"
p=$(live_pod stats-monitor monitoring)
[ -n "$p" ] || fail "no Pod"
v=$(kubectl -n monitoring get pod "$p" -o json | jq -r '[.spec.volumes[].name] | join(" ")')
echo "$v" | grep -qw token || fail "Pod has no volume named token"
echo "$v" | grep -q 'kube-api-access-' && fail "token is still automounted (kube-api-access volume present)"
t=$(kubectl -n monitoring exec "$p" -- cat /var/run/secrets/kubernetes.io/serviceaccount/token 2>/dev/null | cut -c1-3)
[ "$t" = "eyJ" ] && ok "token injected by the projected volume only" || fail "token not readable in the Pod"

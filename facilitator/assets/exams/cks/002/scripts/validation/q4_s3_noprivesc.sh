#!/bin/bash
. "$(dirname "$0")/_lib.sh"
rollout_ok lamp-deployment lamp || fail "rollout not complete"
p=$(live_pod lamp-deployment lamp)
n=$(kubectl -n lamp exec "$p" -- grep NoNewPrivs /proc/1/status 2>/dev/null | awk '{print $2}')
[ "$n" = "1" ] && ok "no_new_privs set" || fail "privilege escalation still allowed (NoNewPrivs=${n:-?})"

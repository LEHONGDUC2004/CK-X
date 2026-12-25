#!/bin/bash
. "$(dirname "$0")/_lib.sh"
rollout_ok shell-box sandbox || fail "Deployment shell-box rollout not complete"
p=$(live_pod shell-box sandbox)
[ -n "$p" ] || fail "no Pod"
kubectl -n sandbox get pod "$p" -o json | jq -e '.spec.containers[0].securityContext.capabilities.add // [] | index("SYS_ADMIN") != null' >/dev/null || fail "SYS_ADMIN removed, test not valid"
o=$(kubectl -n sandbox exec "$p" -- sh -c 'command -v unshare >/dev/null && command -v mount >/dev/null || { echo "99 99"; exit 0; }; unshare -u true >/dev/null 2>&1; a=$?; mkdir -p /tmp/ckx; mount -t tmpfs tmpfs /tmp/ckx >/dev/null 2>&1; b=$?; echo "$a $b"' 2>/dev/null | tail -1)
set -- $o
[ $# -eq 2 ] || fail "could not run the test in the Pod"
[ "$1" != 0 ] && [ "$1" != 127 ] && [ "$1" != 99 ] || fail "unshare still works in the Pod (exit $1)"
[ "$2" != 0 ] && [ "$2" != 127 ] && [ "$2" != 99 ] || fail "mount still works in the Pod (exit $2)"
ok "unshare and mount fail inside the Pod"

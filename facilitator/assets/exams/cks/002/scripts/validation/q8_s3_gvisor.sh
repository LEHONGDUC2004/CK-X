#!/bin/bash
. "$(dirname "$0")/_lib.sh"
for d in api frontend worker; do
  rollout_ok $d server || fail "$d not rolled out"
  p=$(live_pod $d server)
  kubectl -n server exec "$p" -- dmesg 2>/dev/null | grep -qi gvisor || fail "$d is not running in gVisor"
done
ok "all Pods sandboxed"

#!/bin/bash
. "$(dirname "$0")/_lib.sh"
# Every ready log-reader sandbox must mount read-only: an old one may still be terminating (30 s grace).
r=$(node-exec cluster3-control-plane <<'NODE'
ps=$(crictl pods --name log-reader --state ready -q); [ -n "$ps" ] || { echo "no ready Pod"; exit; }
for p in $ps; do
    c=$(crictl ps --pod $p -q --state running | head -1); [ -n "$c" ] || { echo "no running container"; exit; }
    crictl inspect $c | jq -e '.status.mounts[] | select(.containerPath=="/host-log" and .hostPath=="/var/log" and .readonly==true)' >/dev/null || { echo "no read-only /var/log mount at /host-log"; exit; }
done
echo ok
NODE
)
[[ $r == ok ]] || fail "log-reader: $r"

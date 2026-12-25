#!/bin/bash
. "$(dirname "$0")/_lib.sh"
# Every ready log-reader sandbox must mount read-only: an old one may still be terminating (30 s grace).
r=$(node-exec cluster3-control-plane <<'NODE'
ps=$(crictl pods --name log-reader --namespace kube-system --state ready -q); [ -n "$ps" ] || { echo "no ready Pod in namespace kube-system"; exit; }
for p in $ps; do
    c=$(crictl ps --pod $p -q --state running | head -1); [ -n "$c" ] || { echo "no running container"; exit; }
    crictl inspect $c | jq -e '.status.mounts[] | select(.containerPath=="/host-log" and .hostPath=="/var/log" and .readonly==true)' >/dev/null || { echo "no read-only /var/log mount at /host-log"; exit; }
    crictl inspect $c | jq -e '(.status.image.image | test("^(docker[.]io/library/)?busybox:1[.]36$")) and (.info.runtimeSpec.process.args | length==3 and (.[0] | test("^(/bin/)?sh$")) and .[1]=="-c" and (.[2] | test("^ *exec +sleep +86400 *$")))' >/dev/null || { echo "not busybox:1.36 running sh -c exec sleep 86400"; exit; }
done
echo ok
NODE
)
[[ $r == ok ]] || fail "log-reader: $r"

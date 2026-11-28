#!/bin/bash
. "$(dirname "$0")/_lib.sh"
r=$(node-exec cluster3-control-plane 'grep -l "4242" /etc/kubernetes/manifests/* 2>/dev/null | head -1')
[[ -z $r ]] || fail "the static Pod manifest $r still starts it again"
# sleep as PID 1 ignores SIGTERM: the kubelet kills it only after the 30 s grace period.
running() { node-exec cluster3-control-plane 'crictl ps --state running -o json | jq -r ".containers[] | select(.metadata.name==\"worker\") | .id" | while read c; do crictl inspect $c | jq -r ".info.runtimeSpec.process.args | join(\" \")"; done | grep -c "sleep 4242"'; }
for _ in $(seq 1 15); do
    sleep 4
    # gone, and still gone 15 s later (a stopped container of a static Pod is restarted by the kubelet)
    [[ $(running) == 0 ]] && { sleep 15; [[ $(running) == 0 ]] && exit 0; }
done
fail "a container running sleep 4242 is still running on cluster3-control-plane"

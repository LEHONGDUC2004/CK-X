#!/bin/bash
. "$(dirname "$0")/_lib.sh"
for _ in $(seq 1 12); do
    r=$(node-exec cluster3-worker 'echo $(systemctl is-active kubelet) $(systemctl is-enabled kubelet) $(curl -s -m 3 http://127.0.0.1:10248/healthz)')
    [[ $r == "active enabled ok" ]] && exit 0; sleep 5
done
fail "kubelet on cluster3-worker: $r"

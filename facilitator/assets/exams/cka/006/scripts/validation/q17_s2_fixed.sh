#!/bin/bash
. "$(dirname "$0")/_lib.sh"
r=$(node-exec cluster3-control-plane 'grep -q "memory: 64Mi" /etc/kubernetes/manifests/warmup.yaml || { echo "limit not 64Mi"; exit; }; sleep 5; p=$(crictl pods --name warmup --state ready -q | head -1); c=$(crictl ps --pod "$p" --state running -q | head -1); [ -n "$c" ] && crictl logs $c 2>&1 | grep -q warm && echo ok || echo "not running"')
[[ $r == ok ]] || fail "warmup: $r"

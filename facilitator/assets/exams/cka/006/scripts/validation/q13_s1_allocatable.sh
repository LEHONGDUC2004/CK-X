#!/bin/bash
. "$(dirname "$0")/_lib.sh"
m(){ awk -v c="$1" 'BEGIN{ if (c ~ /m$/) { sub(/m$/,"",c); print c+0 } else print c*1000 }'; }
for _ in $(seq 1 12); do
    c=$(kubectl get node cluster2-worker -o jsonpath='{.status.capacity.cpu}'); a=$(kubectl get node cluster2-worker -o jsonpath='{.status.allocatable.cpu}')
    [[ $(( $(m $c) - $(m $a) )) == 500 ]] && exit 0; sleep 5
done
fail "cluster2-worker: capacity cpu $c, allocatable cpu $a (expected 500m less)"

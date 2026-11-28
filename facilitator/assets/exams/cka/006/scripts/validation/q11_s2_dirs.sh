#!/bin/bash
. "$(dirname "$0")/_lib.sh"
rollout_ok collector collect11 || fail "collector is not running"
sleep 6
for p in $(live_pods collector collect11); do
    [[ $(node-exec cluster2-worker "test -s /var/lib/collector/$p/out.log && echo ok") == ok ]] || fail "no /var/lib/collector/$p/out.log on cluster2-worker"
done

#!/bin/bash
. "$(dirname "$0")/_lib.sh"
for n in 0 1; do
    ok=0; for _ in 1 2 3; do [[ $(probe curl -s -m 5 "http://cache-$n.cache.kv4.svc.cluster.local:6379/") == cache-ok ]] && { ok=1; break; }; sleep 3; done
    [[ $ok == 1 ]] || fail "cache-$n.cache.kv4.svc.cluster.local:6379 does not answer cache-ok"
done

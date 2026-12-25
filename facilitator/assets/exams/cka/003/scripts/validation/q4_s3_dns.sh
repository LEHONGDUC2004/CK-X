#!/bin/bash
. "$(dirname "$0")/_lib.sh"
for n in 0 1; do
    ok=0; for _ in $(seq 1 10); do
        r=$(probe curl -sS -m 10 "http://cache-$n.cache.kv4.svc.cluster.local:6379/"); rc=$?
        [[ $rc == 2 ]] && fail "check pod could not run"
        [[ $r == cache-ok ]] && { ok=1; break; }; sleep 6
    done
    [[ $ok == 1 ]] || fail "cache-$n.cache.kv4.svc.cluster.local:6379 does not answer cache-ok: $r"
done

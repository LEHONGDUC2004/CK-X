#!/bin/bash
. "$(dirname "$0")/_lib.sh"
kubectl get sts kv -n kv >/dev/null 2>&1 || fail "StatefulSet kv not found in namespace kv"
for n in 0 1 2; do pod_ready kv-$n kv || fail "Pod kv-$n is not ready"; done
for n in 0 2; do
    ok=0; for _ in 1 2 3; do r=$(probe curl -s -m 5 "http://kv-$n.kv.kv.svc.cluster.local:6379/"); [[ $r == kv-ok ]] && { ok=1; break; }; sleep 3; done
    [[ $ok == 1 ]] || fail "kv-$n.kv.kv.svc.cluster.local:6379 returns '$r' (expected kv-ok)"
done

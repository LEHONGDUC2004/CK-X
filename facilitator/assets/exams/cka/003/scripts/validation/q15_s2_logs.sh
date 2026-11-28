#!/bin/bash
. "$(dirname "$0")/_lib.sh"
kubectl get pod logger15 -n logs15 >/dev/null 2>&1 || fail "Pod logger15 not found in namespace logs15"
for _ in $(seq 1 10); do kubectl logs logger15 -n logs15 --tail=2 2>/dev/null | grep -q tick && exit 0; sleep 3; done
fail "kubectl logs logger15 -n logs15 fails: $(kubectl logs logger15 -n logs15 --tail=1 2>&1 | head -c 150)"

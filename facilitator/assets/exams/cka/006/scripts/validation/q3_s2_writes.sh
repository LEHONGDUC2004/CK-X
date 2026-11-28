#!/bin/bash
. "$(dirname "$0")/_lib.sh"
kubectl get deploy writer -n perm3 >/dev/null 2>&1 || fail "Deployment writer not found"
rollout_ok writer perm3 || fail "writer is not running"
p=$(live_pods writer perm3 | head -1)
[[ $(kubectl exec $p -n perm3 -- id -u 2>/dev/null) == 1000 ]] || fail "writer does not run as user 1000"
kubectl logs $p -n perm3 2>/dev/null | grep -q writable || fail "writer could not write to /data"

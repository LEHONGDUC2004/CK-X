#!/bin/bash
. "$(dirname "$0")/_lib.sh"
pod_ready resolver dns12 || fail "Pod resolver is not running"
# busybox nslookup ignores the search list; ping resolves through libc, which applies search + ndots.
kubectl exec resolver -n dns12 -- ping -c1 -W1 kubernetes.default 2>&1 | grep -q '(10\.96\.0\.1)' || fail "resolver cannot resolve kubernetes.default"

#!/bin/bash
. "$(dirname "$0")/_lib.sh"
pod_ready resolver dns12 || fail "Pod resolver is not running"
# the default cluster DNS resolves kubernetes.default too: only count it with the asked search list in place
kubectl exec resolver -n dns12 -- cat /etc/resolv.conf 2>/dev/null | grep -q '^search.*corp\.internal' || fail "resolv.conf of resolver does not search corp.internal"
# busybox nslookup ignores the search list; ping resolves through libc, which applies search + ndots.
kubectl exec resolver -n dns12 -- ping -c1 -W1 kubernetes.default 2>&1 | grep -q '(10\.96\.0\.1)' || fail "resolver cannot resolve kubernetes.default"

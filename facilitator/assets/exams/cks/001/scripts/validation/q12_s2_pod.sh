#!/bin/bash
. "$(dirname "$0")/_lib.sh"
pod_ready sandboxed sandbox || fail "Pod sandboxed in namespace sandbox is not Ready"
rc=$(kubectl -n sandbox get pod sandboxed -o jsonpath='{.spec.runtimeClassName}')
[[ $rc == gvisor ]] || fail "Pod runtimeClassName=$rc"
inner=$(kubectl -n sandbox exec sandboxed -- uname -r 2>/dev/null | tr -d '\r\n')
host=$(node-exec cluster2-worker 'uname -r' | tr -d '\r\n')
[[ -n $inner && $inner != "$host" ]] || fail "Pod kernel '$inner' equals the node kernel '$host': not sandboxed"
exit 0

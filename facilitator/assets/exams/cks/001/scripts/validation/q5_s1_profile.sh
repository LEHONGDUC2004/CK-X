#!/bin/bash
. "$(dirname "$0")/_lib.sh"
# some file under the kubelet seccomp dir on cluster1-worker must equal the given profile
want=$(node-exec cluster1-worker 'cat /opt/course/5/deny-chmod.json' | jq -cS .) || fail "given profile unreadable"
files=$(node-exec cluster1-worker 'find /var/lib/kubelet/seccomp -type f 2>/dev/null')
[[ -n $files ]] || fail "nothing under /var/lib/kubelet/seccomp on cluster1-worker"
for f in $files; do
  got=$(node-exec cluster1-worker "cat '$f'" 2>/dev/null | jq -cS . 2>/dev/null)
  [[ -n $got && $got == "$want" ]] && exit 0
done
fail "no profile under /var/lib/kubelet/seccomp equals deny-chmod.json"

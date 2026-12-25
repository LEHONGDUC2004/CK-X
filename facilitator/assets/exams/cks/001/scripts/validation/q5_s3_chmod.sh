#!/bin/bash
. "$(dirname "$0")/_lib.sh"
pod_ready chmod-guard seccomp || fail "Pod chmod-guard is not Ready"
kubectl -n seccomp exec chmod-guard -- sh -c 'touch /tmp/ckx-f' >/dev/null 2>&1 || fail "touch fails in the Pod"
o=$(kubectl -n seccomp exec chmod-guard -- sh -c 'chmod 600 /tmp/ckx-f 2>&1; echo rc=$?')
[[ $o == *"not permitted"* && $o != *"rc=0"* ]] || fail "chmod was not denied with EPERM: $o"
exit 0

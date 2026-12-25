#!/bin/bash
. "$(dirname "$0")/_lib.sh"
pod_ready chmod-guard seccomp || fail "Pod chmod-guard in namespace seccomp is not Ready"
kubectl -n seccomp get pod chmod-guard -o json | ckx_jq -e '
  ([.spec.securityContext.seccompProfile, (.spec.containers[].securityContext.seccompProfile)] | map(select(. != null and .type=="Localhost")) | length > 0)
  and .spec.containers[0].image == "busybox:1.37"' >/dev/null || fail "chmod-guard does not use a Localhost seccomp profile / busybox:1.37"
exit 0

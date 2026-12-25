#!/bin/bash
. "$(dirname "$0")/_q13.sh"
flag_ok etcd --client-cert-auth=true || fail "etcd: running Pod does not have --client-cert-auth=true and Ready"
exit 0

#!/bin/bash
. "$(dirname "$0")/_q13.sh"
flag_ok kube-apiserver --profiling=false || fail "apiserver: running Pod does not have --profiling=false and Ready"
exit 0

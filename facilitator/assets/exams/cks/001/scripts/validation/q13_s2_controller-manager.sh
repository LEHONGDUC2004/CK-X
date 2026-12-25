#!/bin/bash
. "$(dirname "$0")/_q13.sh"
flag_ok kube-controller-manager --profiling=false || fail "controller-manager: running Pod does not have --profiling=false and Ready"
exit 0

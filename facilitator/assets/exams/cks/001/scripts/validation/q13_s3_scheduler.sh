#!/bin/bash
. "$(dirname "$0")/_q13.sh"
flag_ok kube-scheduler --profiling=false || fail "scheduler: running Pod does not have --profiling=false and Ready"
exit 0

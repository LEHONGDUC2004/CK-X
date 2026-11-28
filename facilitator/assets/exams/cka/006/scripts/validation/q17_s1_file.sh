#!/bin/bash
. "$(dirname "$0")/_lib.sh"
r=$(node-exec cluster3-control-plane 'read p reason < /opt/cka/crash.txt 2>/dev/null; echo "$p $reason"')
[[ $r == "warmup-cluster3-control-plane OOMKilled" ]] || fail "/opt/cka/crash.txt holds '$r'"

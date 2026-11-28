#!/bin/bash
. "$(dirname "$0")/_lib.sh"
r=$(node-exec cluster3-control-plane 'p=$(crictl pods --name node-guard --state ready -q | head -1); [ -n "$p" ] && crictl ps --pod $p --state running -q | grep -q . && echo ok || echo no')
[[ $r == ok ]] || fail "node-guard does not run on cluster3-control-plane"

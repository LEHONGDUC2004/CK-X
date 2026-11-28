#!/bin/bash
. "$(dirname "$0")/_lib.sh"
r=$(node-exec cluster3-worker 'echo $(systemctl is-active containerd) $(systemctl is-enabled containerd)')
[[ $r == "active enabled" ]] || fail "containerd is '$r' (expected active enabled)"

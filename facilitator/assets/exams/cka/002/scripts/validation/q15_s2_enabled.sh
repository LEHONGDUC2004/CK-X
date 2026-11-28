#!/bin/bash
. "$(dirname "$0")/_lib.sh"
r=$(node-exec cluster3-worker 'echo $(systemctl is-enabled containerd) $(systemctl is-enabled kubelet)')
[[ $r == "enabled enabled" ]] || fail "containerd / kubelet are '$r' at boot (expected enabled enabled)"

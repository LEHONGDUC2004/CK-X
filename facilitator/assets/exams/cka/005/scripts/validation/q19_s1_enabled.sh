#!/bin/bash
. "$(dirname "$0")/_lib.sh"
[[ $(node-exec cluster3-worker 'systemctl is-enabled kubelet') == enabled ]] || fail "kubelet does not start at boot"

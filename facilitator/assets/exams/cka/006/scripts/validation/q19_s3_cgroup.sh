#!/bin/bash
. "$(dirname "$0")/_lib.sh"
v=$(node-exec cluster3-worker "awk '/^cgroupDriver:/{print \$2}' /var/lib/kubelet/config.yaml")
[[ $v == systemd ]] || fail "cgroupDriver in /var/lib/kubelet/config.yaml is '$v' (the node uses systemd)"

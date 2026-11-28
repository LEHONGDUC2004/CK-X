#!/bin/bash
. "$(dirname "$0")/_lib.sh"
r=$(node-exec cluster2-worker "awk '/^maxPods:/{print \$2}' /var/lib/kubelet/config.yaml; systemctl is-active kubelet" | tr '\n' ' ')
[[ $r == "50 active " ]] || fail "maxPods in /var/lib/kubelet/config.yaml / kubelet = '$r' (expected 50 and an active kubelet)"

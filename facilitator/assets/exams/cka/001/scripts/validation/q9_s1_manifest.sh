#!/bin/bash
. "$(dirname "$0")/_lib.sh"
d=$(node-exec cluster2-control-plane "awk '/staticPodPath/{print \$2}' /var/lib/kubelet/config.yaml")
[[ -n $d ]] || fail "cannot read the static Pod path of cluster2-control-plane"
node-exec cluster2-control-plane "grep -lE '^  name: *ping-static\$|name: ping-static' $d/* 2>/dev/null" | grep -q . || fail "no manifest for ping-static in $d on cluster2-control-plane"

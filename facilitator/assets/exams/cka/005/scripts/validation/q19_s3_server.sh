#!/bin/bash
. "$(dirname "$0")/_lib.sh"
s=$(node-exec cluster3-worker "awk '/server:/{print \$2}' /etc/kubernetes/kubelet.conf")
[[ $s == https://cluster3-control-plane:6443 ]] || fail "the kubelet kubeconfig points at $s"

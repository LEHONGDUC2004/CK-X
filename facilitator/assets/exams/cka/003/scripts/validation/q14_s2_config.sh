#!/bin/bash
. "$(dirname "$0")/_lib.sh"
r=$(node-exec cluster3-worker 'grep -o -- "--kubeconfig=[^ \"]*" /etc/systemd/system/kubelet.service.d/10-kubeadm.conf; systemctl is-enabled kubelet' | tr '\n' ' ')
[[ $r == "--kubeconfig=/etc/kubernetes/kubelet.conf enabled " ]] || fail "kubelet drop-in / boot: '$r'"

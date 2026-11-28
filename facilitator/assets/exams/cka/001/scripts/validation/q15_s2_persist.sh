#!/bin/bash
. "$(dirname "$0")/_lib.sh"
r=$(node-exec cluster3-worker 'echo "$(systemctl is-enabled kubelet) $(awk "/^containerRuntimeEndpoint:/{print \$2}" /var/lib/kubelet/config.yaml)"')
[[ $r == "enabled unix:///run/containerd/containerd.sock" ]] || fail "kubelet is '${r%% *}' with runtime endpoint '${r#* }' (expected enabled, unix:///run/containerd/containerd.sock)"

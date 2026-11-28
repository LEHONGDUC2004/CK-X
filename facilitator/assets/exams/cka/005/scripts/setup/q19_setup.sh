#!/bin/bash
# Q19: kubelet disabled, clientCAFile that does not exist, kubeconfig on the wrong API port.
node-exec cluster3-worker <<'NODE'
sed -i 's#^\(  *clientCAFile:\).*#\1 /etc/kubernetes/pki/ca.crt#; s#^\(  *clientCAFile:\).*#\1 /etc/kubernetes/pki/ca-old.crt#' /var/lib/kubelet/config.yaml
sed -i 's#\(server: https://cluster3-control-plane\):[0-9]*#\1:6444#' /etc/kubernetes/kubelet.conf
systemctl disable kubelet >/dev/null 2>&1; systemctl stop kubelet
NODE
exit 0

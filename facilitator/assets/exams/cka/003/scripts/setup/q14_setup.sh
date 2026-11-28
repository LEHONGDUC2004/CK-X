#!/bin/bash
# Q14: the kubelet drop-in points at a kubeconfig that does not exist.
node-exec cluster3-worker <<'NODE'
f=/etc/systemd/system/kubelet.service.d/10-kubeadm.conf
rm -f /etc/kubernetes/kubelet-old.conf
sed -i 's#--kubeconfig=/etc/kubernetes/kubelet-old.conf#--kubeconfig=/etc/kubernetes/kubelet.conf#; s#--kubeconfig=/etc/kubernetes/kubelet.conf#--kubeconfig=/etc/kubernetes/kubelet-old.conf#' $f
systemctl daemon-reload; systemctl restart kubelet
NODE
exit 0

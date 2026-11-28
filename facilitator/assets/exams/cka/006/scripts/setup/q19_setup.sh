#!/bin/bash
# Q19: containerd stopped and disabled, kubelet drop-in starts a binary that does not exist, cgroupfs driver.
node-exec cluster3-worker <<'NODE'
D=/etc/systemd/system/kubelet.service.d/10-kubeadm.conf
sed -i 's#^ExecStart=/usr/local/bin/kubelet #ExecStart=/usr/bin/kubelet #' $D
sed -i 's#^ExecStart=/usr/bin/kubelet #ExecStart=/usr/local/bin/kubelet #' $D
sed -i 's/^cgroupDriver: .*/cgroupDriver: cgroupfs/' /var/lib/kubelet/config.yaml
systemctl daemon-reload
systemctl disable containerd >/dev/null 2>&1; systemctl stop containerd
systemctl restart kubelet
NODE
exit 0

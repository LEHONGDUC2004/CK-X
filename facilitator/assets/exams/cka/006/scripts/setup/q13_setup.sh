#!/bin/bash
# Q13: kubelet without systemReserved.
node-exec cluster2-worker "sed -i '/^systemReserved:/,/^[^ ]/{/^systemReserved:/d;/^  /d}' /var/lib/kubelet/config.yaml; systemctl restart kubelet"
exit 0

#!/bin/bash
# Q11: kubelet with the default maxPods.
node-exec cluster2-worker "sed -i '/^maxPods:/d' /var/lib/kubelet/config.yaml; systemctl restart kubelet"
exit 0

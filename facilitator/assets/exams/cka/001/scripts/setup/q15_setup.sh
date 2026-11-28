#!/bin/bash
# Q15: kubelet points at a CRI-O socket that does not exist, and is disabled.
node-exec cluster3-worker <<'NODE'
c=/var/lib/kubelet/config.yaml
sed -i 's#^containerRuntimeEndpoint:.*#containerRuntimeEndpoint: unix:///var/run/crio/crio.sock#' $c
grep -q '^containerRuntimeEndpoint:' $c || echo 'containerRuntimeEndpoint: unix:///var/run/crio/crio.sock' >> $c
systemctl disable kubelet >/dev/null 2>&1
systemctl restart kubelet
NODE
exit 0

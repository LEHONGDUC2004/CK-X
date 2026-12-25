#!/bin/bash
# Q15: kubelet points at a CRI-O socket that does not exist, and is disabled.
node-exec cluster3-worker <<'NODE'
c=/var/lib/kubelet/config.yaml
sed -i 's#^containerRuntimeEndpoint:.*#containerRuntimeEndpoint: unix:///var/run/crio/crio.sock#' $c
grep -q '^containerRuntimeEndpoint:' $c || echo 'containerRuntimeEndpoint: unix:///var/run/crio/crio.sock' >> $c
systemctl disable kubelet >/dev/null 2>&1
systemctl restart kubelet
NODE
# Q16 stops the controller manager next: without it the node would never be marked NotReady.
kubectl wait --for=condition=Ready=Unknown node/cluster3-worker --timeout=150s >/dev/null || exit 1
exit 0

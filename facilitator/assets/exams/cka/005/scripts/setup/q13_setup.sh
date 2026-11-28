#!/bin/bash
node-exec cluster2-worker <<'NODE'
c=/var/lib/kubelet/config.yaml
awk '/^evictionHard:/{s=1; next} s && /^  /{next} {s=0; print}' $c > /tmp/k.yaml && cat /tmp/k.yaml > $c
systemctl restart kubelet
NODE
exit 0

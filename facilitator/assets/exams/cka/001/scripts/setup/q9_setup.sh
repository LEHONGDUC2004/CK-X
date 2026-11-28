#!/bin/bash
# Q9: no ping-static manifest on the control plane.
node-exec cluster2-control-plane 'grep -l "name: ping-static" /etc/kubernetes/manifests/* 2>/dev/null | xargs -r rm -f'
for _ in $(seq 1 30); do kubectl get pod ping-static-cluster2-control-plane >/dev/null 2>&1 || break; sleep 2; done
exit 0

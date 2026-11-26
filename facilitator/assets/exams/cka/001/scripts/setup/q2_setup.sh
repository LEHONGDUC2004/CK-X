#!/bin/bash
# Setup for Question 2: the worker node starts without the static pod
node-exec k3d-cluster-agent-0 'rm -f /var/lib/rancher/k3s/agent/pod-manifests/static-web.yaml' >/dev/null 2>&1 || true
exit 0

#!/bin/bash
# Validate Question 2, Step 1: the manifest is in the k3s kubelet's static pod directory on the worker node
NODE=k3d-cluster-agent-0
F=/var/lib/rancher/k3s/agent/pod-manifests/static-web.yaml
out=$(node-exec "$NODE" "cat $F" 2>/dev/null)
if [ -z "$out" ]; then
  echo "❌ $F not found on node $NODE"
  exit 1
fi
if ! echo "$out" | grep -q "kind: *Pod"; then
  echo "❌ $F is not a Pod manifest"
  exit 1
fi
if ! echo "$out" | grep -Eq "^ *name: *[\"']?static-web[\"']? *$"; then
  echo "❌ The Pod in $F is not named static-web"
  exit 1
fi
echo "✅ Static pod manifest $F exists on $NODE"
exit 0

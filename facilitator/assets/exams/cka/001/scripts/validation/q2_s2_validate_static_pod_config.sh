#!/bin/bash
# Validate Question 2, Step 2: the kubelet runs it, so its mirror pod is in the API with the right spec
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
NODE=k3d-cluster-agent-0
P=static-web-$NODE
for i in $(seq 1 12); do
  read -r mirror node image port ready <<<"$(kubectl get pod "$P" -n default -o json 2>/dev/null | jq -r '[
      ((.metadata.annotations["kubernetes.io/config.mirror"] // "") | length > 0),
      .spec.nodeName, .spec.containers[0].image,
      any(.spec.containers[0].ports[]?; .containerPort == 80),
      any(.status.containerStatuses[]?; .ready)] | map(tostring) | join(" ")')"
  if [ "$mirror" = true ] && [ "$node" = "$NODE" ] && [ "$image" = "nginx:1.19" ] && [ "$port" = true ] && [ "$ready" = true ]; then
    echo "✅ Static pod $P runs nginx:1.19 on port 80 on $NODE"
    exit 0
  fi
  sleep 5
done
if [ -z "$node" ]; then
  echo "❌ Mirror pod $P not found in namespace default (the kubelet creates it from the manifest)"
else
  echo "❌ $P: mirror=$mirror node=$node image=$image port80=$port ready=$ready"
fi
exit 1

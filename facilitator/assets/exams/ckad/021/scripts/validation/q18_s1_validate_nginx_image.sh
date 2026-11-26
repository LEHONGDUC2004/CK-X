#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
img=$(kubectl get deployment worker-deploy -n bastion -o jsonpath='{.spec.template.spec.containers[?(@.name=="nginx")].image}' 2>/dev/null)
# Setup is revision 1 with these images already: the update plus the undo make revision >= 3
rev=$(kubectl get deployment worker-deploy -n bastion -o jsonpath='{.metadata.annotations.deployment\.kubernetes\.io/revision}' 2>/dev/null)
if [[ "$img" == "nginx:1.24.0" ]] && [ "${rev:-0}" -ge 3 ] 2>/dev/null; then
  echo "Success: nginx image is $img after the update and rollback (revision $rev)"
  exit 0
fi
echo "Error: nginx image is '$img' at revision '$rev', expected nginx:1.24.0 at revision >= 3 (update, then rollout undo)"
exit 1

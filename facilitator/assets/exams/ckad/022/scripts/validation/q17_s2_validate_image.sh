#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
# Setup nginx:1.24 (revision 1) -> update to nginx:1.25 (revision 2) -> rollback brings nginx:1.24 back (revision 3)
image=$(kubectl get deployment glory-deploy -n glory -o jsonpath='{.spec.template.spec.containers[0].image}' 2>/dev/null)
rev=$(kubectl get deployment glory-deploy -n glory -o jsonpath='{.metadata.annotations.deployment\.kubernetes\.io/revision}' 2>/dev/null)
if [ "$image" = "nginx:1.24" ] && [ "${rev:-0}" -ge 3 ] 2>/dev/null; then
  echo "Success: updated and rolled back to nginx:1.24 (revision $rev)"
  exit 0
fi
echo "Error: image '$image' at revision '$rev', expected nginx:1.24 at revision >= 3 (update to nginx:1.25, then rollout undo)"
exit 1

#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
v=$(kubectl get deploy app-v1 -n brook -o jsonpath='{.spec.template.spec.containers[0].image}' 2>/dev/null)
# Setup is revision 1 with nginx:1.20: the update to 1.25 plus the rollback make revision >= 3
rev=$(kubectl get deploy app-v1 -n brook -o jsonpath='{.metadata.annotations.deployment\.kubernetes\.io/revision}' 2>/dev/null)
if [ "$v" = "nginx:1.20" ] && [ "${rev:-0}" -ge 3 ] 2>/dev/null; then echo "Success: image is nginx:1.20 again after the update and rollback (revision $rev)"; exit 0
else echo "Error: image is '$v' at revision '$rev', expected nginx:1.20 at revision >= 3 (update to nginx:1.25, then rollout undo)"; exit 1; fi

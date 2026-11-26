#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
# Setup made revisions 1 (nginx:1.18), 2 (nginx:1.19), 3 (nginx:1.20): undo to revision 2 brings nginx:1.19 back as revision 4
rev=$(kubectl get deployment web-deploy -n tide -o jsonpath='{.metadata.annotations.deployment\.kubernetes\.io/revision}' 2>/dev/null)
img=$(kubectl get deployment web-deploy -n tide -o jsonpath='{.spec.template.spec.containers[0].image}' 2>/dev/null)
if [ "${rev:-0}" -ge 4 ] 2>/dev/null && [ "$img" = "nginx:1.19" ]; then
  echo "Success: rolled back to revision 2 (nginx:1.19, now revision $rev)"
  exit 0
fi
echo "Error: not rolled back to revision 2 (revision '$rev', image '$img'; expected nginx:1.19 at revision >= 4)"
exit 1

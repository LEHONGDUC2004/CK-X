#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
# Setup revisions: 1 nginx:1.14, 2 nginx:1.15, 3 nginx:1.16, 4 nginx:missing-tag (failing).
# rollout undo --to-revision=2 brings nginx:1.15 back as revision 5.
img=$(kubectl get deployment legacy-app -n verse -o jsonpath='{.spec.template.spec.containers[0].image}' 2>/dev/null)
rev=$(kubectl get deployment legacy-app -n verse -o jsonpath='{.metadata.annotations.deployment\.kubernetes\.io/revision}' 2>/dev/null)
if [ "$img" = "nginx:1.15" ] && [ "${rev:-0}" -ge 5 ] 2>/dev/null; then
  echo "Success: legacy-app rolled back to revision 2 (nginx:1.15, now revision $rev)"; exit 0
fi
echo "Error: legacy-app has image '$img' at revision '$rev', expected revision 2's nginx:1.15 (rollout undo --to-revision=2)"; exit 1

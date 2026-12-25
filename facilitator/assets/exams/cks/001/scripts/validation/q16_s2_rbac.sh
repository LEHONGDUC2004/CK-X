#!/bin/bash
. "$(dirname "$0")/_lib.sh"
f=/opt/course/16/auditor.kubeconfig; [[ -s $f ]] || fail "$f missing"
[[ $(kubectl --kubeconfig "$f" --request-timeout=20s auth whoami -o jsonpath='{.status.userInfo.username}' 2>/dev/null) == auditor ]] || fail "kubeconfig does not authenticate as auditor"
can() { kubectl --kubeconfig "$f" --request-timeout=20s auth can-i "$@" 2>/dev/null; }
[[ $(can list pods -n audit) == yes ]] || fail "auditor cannot list Pods in audit"
kubectl --kubeconfig "$f" --request-timeout=20s -n audit get pods >/dev/null 2>&1 || fail "kubectl get pods -n audit fails with the kubeconfig"
for spec in "get pods -n audit" "watch pods -n audit" "list pods -n default" "list pods -A" "get secrets -n audit" "list secrets -n audit" "delete pods -n audit" "create pods -n audit" "list deployments -n audit"; do
  [[ $(can $spec) == no ]] || fail "auditor can: $spec"
done
exit 0

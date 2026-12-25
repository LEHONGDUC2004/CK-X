#!/bin/bash
. "$(dirname "$0")/_lib.sh"
kubectl get clusterrolebinding auditors >/dev/null 2>&1 || fail "ClusterRoleBinding auditors not found"
[[ $(kubectl auth can-i list pods -A --as=ckx-auditor --as-group=auditors 2>/dev/null) == yes ]] || fail "auditors have no read access at all"
for x in "list statefulsets.apps" "get secrets" "list secrets" "delete pods" "update deployments.apps" "create configmaps" "get persistentvolumes" "list roles.rbac.authorization.k8s.io"; do
    set -- $x; [[ $(kubectl auth can-i $1 $2 -A --as=ckx-auditor --as-group=auditors 2>/dev/null) == no ]] || fail "auditors may also $1 $2"
done

#!/bin/bash
. "$(dirname "$0")/_lib.sh"
kubectl get clusterrolebinding auditors -o json 2>/dev/null | ckx_jq -e '.roleRef.name=="auditor" and any(.subjects[]?; .kind=="Group" and .name=="auditors")' >/dev/null || fail "ClusterRoleBinding auditors does not bind ClusterRole auditor to group auditors"
for r in pods deployments.apps services configmaps nodes; do for v in get list watch; do
    [[ $(kubectl auth can-i $v $r -A --as=ckx-auditor --as-group=auditors 2>/dev/null) == yes ]] || fail "auditors cannot $v $r"
done; done

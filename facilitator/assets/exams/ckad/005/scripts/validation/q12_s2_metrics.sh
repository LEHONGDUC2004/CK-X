#!/bin/bash
. "$(dirname "$0")/_lib.sh"
as=system:serviceaccount:team-x:reader
[[ $(kubectl auth can-i list pods -n metrics --as=$as 2>/dev/null) == yes ]] || fail "reader cannot list Pods in metrics"
for x in "get secrets metrics" "delete pods metrics" "list pods team-x" "list pods default" "get pods metrics" "watch pods metrics"; do
    set -- $x; [[ $(kubectl auth can-i $1 $2 -n $3 --as=$as 2>/dev/null) == no ]] || fail "reader may also $1 $2 in $3"
done
kubectl get clusterrolebindings -o json | jq -e 'any(.items[]; any(.subjects[]?; .kind=="ServiceAccount" and .name=="reader" and .namespace=="team-x"))' >/dev/null \
    && fail "a ClusterRoleBinding grants permissions to reader"
exit 0

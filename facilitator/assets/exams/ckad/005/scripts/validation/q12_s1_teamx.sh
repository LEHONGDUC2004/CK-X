#!/bin/bash
. "$(dirname "$0")/_lib.sh"
kubectl get sa reader -n team-x >/dev/null 2>&1 || fail "ServiceAccount reader not found in namespace team-x"
as=system:serviceaccount:team-x:reader
can() { kubectl auth can-i "$1" "$2" -n team-x --as=$as 2>/dev/null; }
[[ $(can get secret/app-config) == yes ]] || fail "reader cannot get Secret app-config"
[[ $(can create configmaps) == yes ]] || fail "reader cannot create ConfigMaps in team-x"
for x in "get secret/db-root" "list secrets" "watch secrets" "delete configmaps" "update secret/app-config" "get pods" "get configmaps" "list configmaps" "update configmaps" "patch configmaps" "create secrets" "delete secret/app-config"; do
    set -- $x; [[ $(can $1 $2) == no ]] || fail "reader may also $1 $2 in team-x"
done

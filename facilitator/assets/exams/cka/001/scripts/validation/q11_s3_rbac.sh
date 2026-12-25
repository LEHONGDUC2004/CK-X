#!/bin/bash
. "$(dirname "$0")/_lib.sh"
for v in get list watch; do [[ $(kubectl auth can-i $v pods -n dev --as=ana 2>/dev/null) == yes ]] || fail "ana cannot $v pods in dev"; done
for x in "delete pods dev" "create pods dev" "list secrets dev" "list pods default" "list deployments dev" "update pods dev" "patch pods dev" "deletecollection pods dev" "get secrets dev" "get configmaps dev"; do
    set -- $x; [[ $(kubectl auth can-i $1 $2 -n $3 --as=ana 2>/dev/null) == no ]] || fail "ana may also $1 $2 in $3"
done
{ kubectl get role pod-reader -n dev && kubectl get rolebinding ana-pod-reader -n dev; } >/dev/null 2>&1 || fail "Role pod-reader / RoleBinding ana-pod-reader missing"

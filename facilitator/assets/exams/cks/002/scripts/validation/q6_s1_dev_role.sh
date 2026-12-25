#!/bin/bash
. "$(dirname "$0")/_lib.sh"
kubectl -n rbac-dev get role dev-role >/dev/null 2>&1 || fail "Role dev-role was deleted"
as="--as=system:serviceaccount:rbac-dev:dev-sa -n rbac-dev"
for v in get list watch; do [ "$(kubectl auth can-i $v pods $as)" = "yes" ] || fail "cannot $v pods"; done
for x in "delete pods" "create pods" "update pods" "get secrets" "list configmaps" "create deployments.apps" "delete deployments.apps"; do
  [ "$(kubectl auth can-i $x $as)" = "no" ] || fail "still allowed: $x"
done
n=$(kubectl -n rbac-dev get role dev-role -o json | jq '[.rules[] | .verbs[]] | unique | length')
[ "$n" = "3" ] || fail "dev-role must have exactly get, list, watch"
ok "dev-role restricted to reading pods"

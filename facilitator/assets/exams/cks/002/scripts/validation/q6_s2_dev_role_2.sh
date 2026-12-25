#!/bin/bash
. "$(dirname "$0")/_lib.sh"
kubectl -n rbac-dev get role dev-role-2 >/dev/null 2>&1 || fail "Role dev-role-2 missing"
r=$(kubectl -n rbac-dev get rolebinding dev-rb-2 -o jsonpath='{.roleRef.name}/{.subjects[0].kind}/{.subjects[0].name}' 2>/dev/null)
[ "$r" = "dev-role-2/ServiceAccount/dev-sa" ] || fail "RoleBinding dev-rb-2 is '$r'"
as="--as=system:serviceaccount:rbac-dev:dev-sa -n rbac-dev"
[ "$(kubectl auth can-i update deployments.apps $as)" = "yes" ] || fail "cannot update deployments"
for v in get list create delete patch; do
  [ "$(kubectl auth can-i $v deployments.apps $as)" = "no" ] || fail "can also $v deployments"
done
ok "dev-role-2 allows only update on deployments"

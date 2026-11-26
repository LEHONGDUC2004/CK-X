#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
ok(){ echo "OK: $*"; exit 0; }
fail(){ echo "ERR: $*"; exit 1; }
kubectl -n rbac-dev get role dev-role-2 >/dev/null 2>&1 || fail "role dev-role-2 missing"
r=$(kubectl -n rbac-dev get rolebinding dev-rb-2 -o jsonpath='{.roleRef.name}/{.subjects[0].kind}/{.subjects[0].name}' 2>/dev/null)
[ "$r" = "dev-role-2/ServiceAccount/dev-sa" ] || fail "dev-rb-2=$r"
as="--as=system:serviceaccount:rbac-dev:dev-sa -n rbac-dev"
[ "$(kubectl auth can-i update deployments.apps $as)" = "yes" ] || fail "cannot update deployments"
[ "$(kubectl auth can-i delete deployments.apps $as)" = "no" ] || fail "can delete deployments"
ok "dev-role-2 ok"

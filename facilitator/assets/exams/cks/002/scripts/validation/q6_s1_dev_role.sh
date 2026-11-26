#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
ok(){ echo "OK: $*"; exit 0; }
fail(){ echo "ERR: $*"; exit 1; }
as="--as=system:serviceaccount:rbac-dev:dev-sa -n rbac-dev"
for v in get list watch; do [ "$(kubectl auth can-i $v pods $as)" = "yes" ] || fail "cannot $v pods"; done
for x in "delete pods" "create pods" "get secrets" "list configmaps" "create deployments.apps"; do
  [ "$(kubectl auth can-i $x $as)" = "no" ] || fail "still allowed: $x"
done
ok "dev-role restricted"

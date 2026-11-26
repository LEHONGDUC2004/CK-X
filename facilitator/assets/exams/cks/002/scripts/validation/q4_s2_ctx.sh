#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
ok(){ echo "OK: $*"; exit 0; }
fail(){ echo "ERR: $*"; exit 1; }
j=$(kubectl -n lamp get deploy lamp-deployment -o json 2>/dev/null) || fail "missing"
echo "$j" | jq -e '.spec.template.spec.containers[0].securityContext | .readOnlyRootFilesystem==true and .allowPrivilegeEscalation==false' >/dev/null || fail "container securityContext incomplete"
kubectl -n lamp exec deploy/lamp-deployment -- touch /probe 2>/dev/null && fail "root filesystem is writable"
ok "hardened"

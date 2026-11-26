#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
ok(){ echo "OK: $*"; exit 0; }
fail(){ echo "ERR: $*"; exit 1; }
r=$(kubectl -n restricted-ns get deploy pss-app -o jsonpath='{.status.readyReplicas}' 2>/dev/null)
[ "${r:-0}" = "2" ] || fail "pss-app not running yet"
l=$(kubectl get ns restricted-ns -o jsonpath='{.metadata.labels.pod-security\.kubernetes\.io/enforce}')
[ "$l" = "restricted" ] || fail "enforce label=$l"
i=$(kubectl -n restricted-ns get deploy pss-app -o jsonpath='{.spec.template.spec.containers[0].image}')
[ "$i" = "nginxinc/nginx-unprivileged:1.27-alpine" ] && ok "unchanged" || fail "image changed to $i"

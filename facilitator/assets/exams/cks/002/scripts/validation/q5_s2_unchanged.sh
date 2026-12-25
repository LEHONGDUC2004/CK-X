#!/bin/bash
. "$(dirname "$0")/_lib.sh"
[ "$(kubectl -n restricted-ns get deploy pss-app -o jsonpath='{.status.readyReplicas}' 2>/dev/null)" = "2" ] || fail "pss-app not running yet"
l=$(kubectl get ns restricted-ns -o jsonpath='{.metadata.labels.pod-security\.kubernetes\.io/enforce}')
[ "$l" = "restricted" ] || fail "enforce label is '$l'"
v=$(kubectl get ns restricted-ns -o jsonpath='{.metadata.labels.pod-security\.kubernetes\.io/enforce-version}')
[ -z "$v" ] || [ "$v" = "latest" ] || fail "enforce-version changed to $v"
i=$(kubectl -n restricted-ns get deploy pss-app -o jsonpath='{.spec.template.spec.containers[0].image}')
[ "$i" = "nginxinc/nginx-unprivileged:1.27-alpine" ] && ok "labels and image unchanged" || fail "image changed to $i"

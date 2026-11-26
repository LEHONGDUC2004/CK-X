#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
ok(){ echo "OK: $*"; exit 0; }
fail(){ echo "ERR: $*"; exit 1; }
c=$(kubectl -n alpine get deploy alpine -o jsonpath='{range .spec.template.spec.containers[*]}{.name}={.image} {end}' 2>/dev/null)
[ "$c" = "alpine-a=alpine:3.19 alpine-c=alpine:3.22 " ] || fail "containers: $c"
r=$(kubectl -n alpine get deploy alpine -o jsonpath='{.status.readyReplicas}')
[ "${r:-0}" -ge 1 ] && ok "$c" || fail "deployment not ready"

#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
ok(){ echo "OK: $*"; exit 0; }
fail(){ echo "ERR: $*"; exit 1; }
j=$(kubectl -n relative-fawn get deploy wordpress -o json 2>/dev/null) || fail "deployment missing"
ic=$(echo "$j" | jq -c '.spec.template.spec.initContainers[0].resources.requests | {cpu, memory}')
mc=$(echo "$j" | jq -c '.spec.template.spec.containers[0].resources.requests | {cpu, memory}')
echo "$mc" | grep -q null && fail "main container requests incomplete: $mc"
[ "$(echo "$mc" | jq -r .cpu)" = "40" ] && fail "requests not adjusted yet"
[ "$ic" = "$mc" ] && ok "requests $mc" || fail "init=$ic main=$mc"

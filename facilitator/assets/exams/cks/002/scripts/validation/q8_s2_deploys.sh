#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
ok(){ echo "OK: $*"; exit 0; }
fail(){ echo "ERR: $*"; exit 1; }
n=$(kubectl -n server get deploy -o json | jq '[.items[] | select(.spec.template.spec.runtimeClassName != "untrusted")] | length')
[ "$n" = "0" ] && ok "all deployments use untrusted" || fail "$n deployment(s) without untrusted"

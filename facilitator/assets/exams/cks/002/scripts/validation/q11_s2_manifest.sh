#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
ok(){ echo "OK: $*"; exit 0; }
fail(){ echo "ERR: $*"; exit 1; }
f=/home/candidate/subtle-bee/deployment.yaml
[ "$(wc -l < $f | tr -d ' ')" = "24" ] || fail "line count changed"
grep -qE '^ +privileged: false$' $f || fail "privileged not set to false"
grep -qE '^ +readOnlyRootFilesystem: true$' $f && grep -qE '^ +runAsUser: 65534$' $f && ok "fixed" || fail "other securityContext fields changed"

#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
ok(){ echo "OK: $*"; exit 0; }
fail(){ echo "ERR: $*"; exit 1; }
c=$(kubectl -n mariadb get deploy mariadb -o jsonpath='{.spec.template.spec.volumes[?(@.name=="mariadb-data")].persistentVolumeClaim.claimName}' 2>/dev/null)
[ "$c" = "mariadb" ] || fail "claimName=$c"
grep -qE "claimName: *[\"']?mariadb[\"']?" /home/candidate/mariadb-deploy.yaml || fail "manifest file not updated"
r=$(kubectl -n mariadb get deploy mariadb -o jsonpath='{.status.readyReplicas}')
[ "${r:-0}" -ge 1 ] && ok "ready" || fail "mariadb not ready"

#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
ok(){ echo "OK: $*"; exit 0; }
fail(){ echo "ERR: $*"; exit 1; }
[ "$(cat /home/candidate/user.txt 2>/dev/null | tr -d '\n')" = "db-admin-7f3" ] || fail "user.txt wrong"
[ "$(cat /home/candidate/pass.txt 2>/dev/null | tr -d '\n')" = 'q9#Lm2!vXt8' ] && ok "files ok" || fail "pass.txt wrong"

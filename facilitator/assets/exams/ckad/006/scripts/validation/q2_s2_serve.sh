#!/bin/bash
. "$(dirname "$0")/_lib.sh"
kubectl get deploy migrator -n migrate >/dev/null 2>&1 || fail "Deployment migrator not found in namespace migrate"
rollout_ok migrator migrate || fail "Deployment migrator is not fully rolled out"
p=$(live_pods migrator migrate | head -1); ip=$(kubectl get pod "$p" -n migrate -o jsonpath='{.status.podIP}')
r=$(probe curl -s -m 5 "http://$ip/schema.sql") || fail "check pod could not run"
[[ $r == 'CREATE TABLE orders (id int);' ]] || fail "Pod $p serves '$r' at /schema.sql"

#!/bin/bash
. "$(dirname "$0")/_lib.sh"
kubectl get deploy orders -n orders >/dev/null 2>&1 || fail "Deployment orders not found in namespace orders"
rollout_ok orders orders || fail "Deployment orders does not run 2 ready Pods"
p=$(live_pods orders orders | head -1)
[[ $(kubectl exec "$p" -n orders -- printenv DB_HOST 2>/dev/null) == orders-db ]] || fail "DB_HOST in Pod $p is not orders-db"
[[ $(kubectl exec "$p" -n orders -- cat /etc/tls/tls.crt 2>/dev/null) == CERT-ORDERS ]] || fail "/etc/tls/tls.crt in Pod $p is not the orders certificate"
u=$(kubectl exec "$p" -n orders -- id -u 2>/dev/null); [[ -n $u && $u != 0 ]] || fail "Pod $p runs as user '$u'"

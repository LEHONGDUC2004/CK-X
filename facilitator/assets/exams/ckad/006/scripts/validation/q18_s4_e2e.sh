#!/bin/bash
. "$(dirname "$0")/_lib.sh"
kubectl get networkpolicy store-ingress -n data18 >/dev/null 2>&1 && kubectl get networkpolicy ui-egress -n web18 >/dev/null 2>&1 || fail "a NetworkPolicy was deleted"
ok=0; for _ in 1 2 3; do [[ $(kubectl exec ui -n web18 -- curl -s -m 5 http://store.data18 2>/dev/null) == store-ok ]] && { ok=1; break; }; sleep 3; done
[[ $ok == 1 ]] || fail "curl http://store.data18 in Pod ui does not answer store-ok"
ip=$(kubectl get pods -n data18 -l app=store -o jsonpath='{.items[0].status.podIP}')
r=$(probe curl -s -m 4 "http://$ip:8080/"); rc=$?
[[ $rc == 2 ]] && fail "check pod could not run"
[[ $r == store-ok ]] && fail "Pods outside namespace web18 can reach the store Pods"
exit 0

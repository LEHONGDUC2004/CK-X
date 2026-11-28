#!/bin/bash
. "$(dirname "$0")/_lib.sh"
ip=$(kubectl get pod db -n vault -o jsonpath='{.status.podIP}' 2>/dev/null); [[ -n $ip ]] || fail "Pod db not found in namespace vault"
r=$(kubectl exec other -n vault -- curl -s -m 4 "http://$ip:5432/" 2>/dev/null)
[[ $r == db-ok ]] && fail "Pod other can reach db"
r=$(probe curl -s -m 4 "http://$ip:5432/"); rc=$?
[[ $rc == 2 ]] && fail "check pod could not run"
[[ $r == db-ok ]] && fail "Pods in other namespaces can reach db"
exit 0

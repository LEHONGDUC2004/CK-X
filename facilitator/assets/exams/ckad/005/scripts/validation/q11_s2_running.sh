#!/bin/bash
. "$(dirname "$0")/_lib.sh"
kubectl get deploy secure-web -n hardened >/dev/null 2>&1 || fail "Deployment secure-web not found in namespace hardened"
rollout_ok secure-web hardened || fail "Deployment secure-web is not fully rolled out"
p=$(live_pods secure-web hardened | head -1)
u=$(kubectl exec "$p" -n hardened -c nginx -- id -u 2>/dev/null) g=$(kubectl exec "$p" -n hardened -c nginx -- id -g 2>/dev/null)
[[ $u:$g == 101:101 ]] || fail "Pod $p runs as $u:$g (expected 101:101)"
ip=$(kubectl get pod "$p" -n hardened -o jsonpath='{.status.podIP}')
r=$(probe curl -s -m 5 "http://$ip:8080/") || fail "check pod could not run"
[[ $r == hardened-ok ]] || fail "Pod $p answers '$r' on 8080 (expected hardened-ok)"

#!/bin/bash
. "$(dirname "$0")/_lib.sh"
kubectl get networkpolicy allow-monitoring -n team-a >/dev/null 2>&1 || fail "NetworkPolicy allow-monitoring not found in namespace team-a"
kubectl wait --for=condition=Ready pod/intruder -n monitoring --timeout=60s >/dev/null 2>&1
r=$(kubectl exec intruder -n monitoring -- wget -qO- -T 3 http://metrics-api.team-a:9090 2>/dev/null)
[[ $r != *metrics-ok* ]] || fail "Pods without role=scraper in monitoring can reach metrics-api"

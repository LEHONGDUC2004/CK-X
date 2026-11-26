#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
# web-service must route to Pods of both Deployments: web-app (version=v1) and web-app-canary (version=v2)
eps=" $(kubectl get endpoints web-service -n default -o jsonpath='{range .subsets[*].addresses[*]}{.ip}{" "}{end}' 2>/dev/null) "
count() { local n=0 ip; for ip in $(kubectl get pods -n default -l "app=webapp,version=$1" -o jsonpath='{.items[*].status.podIP}' 2>/dev/null); do case "$eps" in *" $ip "*) n=$((n+1));; esac; done; echo $n; }
v1=$(count v1); v2=$(count v2)
if [ "$v1" -ge 1 ] && [ "$v2" -ge 1 ]; then echo "Success: web-service has endpoints from both deployments (v1: $v1, v2: $v2)"; exit 0; else echo "Error: web-service endpoints include $v1 version=v1 and $v2 version=v2 Pods, expected both"; exit 1; fi

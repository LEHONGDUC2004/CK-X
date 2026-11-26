#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
ok(){ echo "OK: $*"; exit 0; }
fail(){ echo "ERR: $*"; exit 1; }
j=$(kubectl -n relative get svc nodeport-service -o json 2>/dev/null) || fail "service missing"
v=$(echo "$j" | jq -r '.spec.type + "/" + (.spec.ports[0].port|tostring) + "/" + (.spec.ports[0].nodePort|tostring) + "/" + (.spec.ports[0].targetPort|tostring)')
case "$v" in NodePort/80/30080/http|NodePort/80/30080/80) ok "$v" ;; *) fail "service=$v" ;; esac

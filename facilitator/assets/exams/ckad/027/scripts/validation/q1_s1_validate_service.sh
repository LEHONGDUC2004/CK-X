#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
j=$(kubectl -n drill-svc get svc api-svc -o json 2>/dev/null) || { echo "ERR: Service api-svc not found in drill-svc"; exit 1; }
t=$(echo "$j" | jq -r .spec.type); [ "$t" = "ClusterIP" ] || { echo "ERR: type is $t, expected ClusterIP"; exit 1; }
sel=$(echo "$j" | jq -c .spec.selector); [ "$sel" = "{\"app\":\"api\"}" ] || { echo "ERR: selector is $sel, expected exactly app=api"; exit 1; }
p=$(echo "$j" | jq -r ".spec.ports | length, .[0].port, .[0].targetPort" | tr "\n" " "); [ "$p" = "1 80 8080 " ] || { echo "ERR: ports (count port targetPort) = $p, expected 1 80 8080"; exit 1; }
echo "OK"; exit 0

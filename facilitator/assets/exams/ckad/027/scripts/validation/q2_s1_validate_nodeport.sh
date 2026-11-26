#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
j=$(kubectl -n drill-svc get svc shop-public -o json 2>/dev/null) || { echo "ERR: Service shop-public not found"; exit 1; }
t=$(echo "$j" | jq -r .spec.type); [ "$t" = "NodePort" ] || { echo "ERR: type is $t, expected NodePort"; exit 1; }
p=$(echo "$j" | jq -r ".spec.ports[0] | \"\(.port) \(.targetPort) \(.nodePort)\""); case "$p" in "80 8080 30091"|"80 http 30091") ;; *) echo "ERR: port/targetPort/nodePort = $p, expected 80 8080 30091"; exit 1;; esac
echo "OK"; exit 0

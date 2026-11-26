#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
c=$(kubectl -n drill-cfg get cm web-cfg -o json 2>/dev/null | jq -cS ".data") 
[ "$c" = "{\"MODE\":\"prod\",\"PORT\":\"8080\"}" ] || { echo "ERR: ConfigMap web-cfg data is $c"; exit 1; }
s=$(kubectl -n drill-cfg get secret web-sec -o json 2>/dev/null | jq -cS ".data | map_values(@base64d)")
[ "$s" = "{\"API_TOKEN\":\"xyz-789\",\"DB_PASS\":\"s3cr3t\",\"DB_USER\":\"admin\"}" ] || { echo "ERR: Secret web-sec data is $s"; exit 1; }
echo "OK"; exit 0

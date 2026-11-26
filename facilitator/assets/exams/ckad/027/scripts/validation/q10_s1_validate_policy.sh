#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
j=$(kubectl -n drill-net get networkpolicy db-allow -o json 2>/dev/null) || { echo "ERR: NetworkPolicy db-allow not found"; exit 1; }
echo "$j" | jq -e ".spec.podSelector.matchLabels == {\"app\":\"db\"} and (.spec.policyTypes | index(\"Ingress\") != null) and (.spec.ingress | length == 1)" >/dev/null || { echo "ERR: must select app=db, policyTypes Ingress, exactly one ingress rule"; exit 1; }
echo "OK"; exit 0

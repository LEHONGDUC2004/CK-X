#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
n=$(kubectl -n drill-svc get endpoints api-svc -o json 2>/dev/null | jq "[.subsets[]?.addresses[]?] | length")
[ "${n:-0}" -ge 2 ] || { echo "ERR: api-svc has ${n:-0} endpoints, expected the 2 api-server pods"; exit 1; }
echo "OK"; exit 0

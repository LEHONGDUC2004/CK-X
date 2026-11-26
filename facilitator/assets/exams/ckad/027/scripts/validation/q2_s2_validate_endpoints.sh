#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
n=$(kubectl -n drill-svc get endpoints shop-public -o json 2>/dev/null | jq "[.subsets[]?.addresses[]?] | length")
[ "${n:-0}" -ge 2 ] || { echo "ERR: shop-public has ${n:-0} endpoints (check the selector)"; exit 1; }
echo "OK"; exit 0

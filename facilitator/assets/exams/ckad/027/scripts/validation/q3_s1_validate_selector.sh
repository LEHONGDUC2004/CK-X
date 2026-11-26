#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
kubectl -n drill-svc get deploy cart -o jsonpath="{.spec.template.metadata.labels.app}" | grep -qx cart || { echo "ERR: Deployment cart was modified (labels must stay app=cart)"; exit 1; }
n=$(kubectl -n drill-svc get endpoints cart-svc -o json 2>/dev/null | jq "[.subsets[]?.addresses[]?] | length")
[ "${n:-0}" -ge 2 ] || { echo "ERR: cart-svc has ${n:-0} endpoints"; exit 1; }
echo "OK"; exit 0

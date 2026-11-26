#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
p=$(kubectl -n drill-svc get endpoints cart-svc -o jsonpath="{.subsets[0].ports[0].port}" 2>/dev/null)
[ "$p" = "8080" ] || { echo "ERR: cart-svc endpoints target port ${p:-none}, expected 8080"; exit 1; }
sp=$(kubectl -n drill-svc get svc cart-svc -o jsonpath="{.spec.ports[0].port}"); [ "$sp" = "80" ] || { echo "ERR: service port changed to $sp, must stay 80"; exit 1; }
echo "OK"; exit 0

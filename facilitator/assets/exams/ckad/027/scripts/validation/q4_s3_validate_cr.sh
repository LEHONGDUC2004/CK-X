#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
r=$(kubectl -n drill-crd get widgets.drill.example.com demo -o jsonpath="{.spec.size} {.spec.color}" 2>/dev/null)
[ "$r" = "3 blue" ] || { echo "ERR: Widget demo in drill-crd has spec \"$r\", expected size=3 color=blue"; exit 1; }
echo "OK"; exit 0

#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
j=$(kubectl get crd widgets.drill.example.com -o json 2>/dev/null) || { echo "ERR: CRD widgets.drill.example.com not found"; exit 1; }
r=$(echo "$j" | jq -r "[.spec.group, .spec.scope, .spec.names.kind, .spec.names.plural, (.spec.names.shortNames // [] | index(\"wd\") != null), ([.spec.versions[] | select(.name==\"v1\" and .served and .storage)] | length)] | map(tostring) | join(\" \")")
[ "$r" = "drill.example.com Namespaced Widget widgets true 1" ] || { echo "ERR: group/scope/kind/plural/shortName wd/v1 served+storage = $r"; exit 1; }
echo "OK"; exit 0

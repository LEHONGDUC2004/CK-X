#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
s=$(kubectl get crd widgets.drill.example.com -o json 2>/dev/null | jq -c ".spec.versions[] | select(.name==\"v1\") | .schema.openAPIV3Schema.properties.spec")
[ -n "$s" ] && [ "$s" != "null" ] || { echo "ERR: CRD widgets.drill.example.com (version v1) or its spec schema not found"; exit 1; }
echo "$s" | jq -e "(.required // [] | sort) == [\"color\",\"size\"] and .properties.size.type==\"integer\" and .properties.color.type==\"string\"" >/dev/null 2>&1 || { echo "ERR: spec schema must require size (integer) and color (string): $s"; exit 1; }
echo "OK"; exit 0

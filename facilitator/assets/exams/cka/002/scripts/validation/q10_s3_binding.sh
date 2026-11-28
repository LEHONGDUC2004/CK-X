#!/bin/bash
. "$(dirname "$0")/_lib.sh"
b=$(kubectl get clusterrolebinding prom-view -o json 2>/dev/null) || fail "ClusterRoleBinding prom-view not found"
jq -e '.roleRef.kind=="ClusterRole" and .roleRef.name=="monitoring-view" and any(.subjects[]?; .kind=="ServiceAccount" and .name=="prom" and .namespace=="monitoring2")' <<<"$b" >/dev/null || fail "prom-view does not bind monitoring-view to ServiceAccount monitoring2/prom"

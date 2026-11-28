#!/bin/bash
. "$(dirname "$0")/_lib.sh"
c=$(kubectl get clusterrole monitoring-view -o json 2>/dev/null) || fail "ClusterRole monitoring-view not found"
jq -e 'any(.aggregationRule.clusterRoleSelectors[]?; .matchLabels["rbac.example.com/aggregate-to-monitoring"]=="true")' <<<"$c" >/dev/null || fail "monitoring-view does not aggregate ClusterRoles labeled rbac.example.com/aggregate-to-monitoring=true"

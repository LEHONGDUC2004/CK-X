#!/bin/bash
. "$(dirname "$0")/_lib.sh"
q=$(kubectl get resourcequota premium-pods -n prio2 -o json 2>/dev/null) || fail "ResourceQuota premium-pods not found in namespace prio2"
jq -e '.spec.hard.pods=="2" and any(.spec.scopeSelector.matchExpressions[]?; .scopeName=="PriorityClass" and .operator=="In" and .values==["premium"])' <<<"$q" >/dev/null || fail "premium-pods does not limit Pods of PriorityClass premium to 2"

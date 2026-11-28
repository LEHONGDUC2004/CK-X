#!/bin/bash
. "$(dirname "$0")/_lib.sh"
j=$(kubectl get job shards -n shards -o json 2>/dev/null) || fail "Job shards not found in namespace shards"
jq -e '.spec.completionMode=="Indexed" and .spec.completions==3 and .spec.parallelism==3' <<<"$j" >/dev/null || fail "Job shards is $(jq -c '.spec | {completionMode,completions,parallelism}' <<<"$j")"
kubectl wait --for=condition=complete job/shards -n shards --timeout=60s >/dev/null 2>&1 || fail "Job shards did not complete"

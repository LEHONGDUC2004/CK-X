#!/bin/bash
. "$(dirname "$0")/_lib.sh"
d=$(kubectl get deploy batch-runner -n batch1 -o json 2>/dev/null) || fail "Deployment batch-runner not found in namespace batch1"
jq -e '.spec.template.spec | (.nodeSelector // {} | length>0) or (.affinity.nodeAffinity != null) or (.nodeName != null)' <<<"$d" >/dev/null || fail "batch-runner is not limited to cluster1-worker2"
rollout_ok batch-runner batch1 || fail "batch-runner is not fully rolled out"
for p in $(live_pods batch-runner batch1); do n=$(kubectl get pod $p -n batch1 -o jsonpath='{.spec.nodeName}'); [[ $n == cluster1-worker2 ]] || fail "Pod $p runs on $n"; done

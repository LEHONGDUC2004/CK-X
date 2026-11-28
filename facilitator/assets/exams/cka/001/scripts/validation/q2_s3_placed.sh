#!/bin/bash
. "$(dirname "$0")/_lib.sh"
kubectl get deploy cache -n ml -o json 2>/dev/null | ckx_jq -e '.spec.template.spec.affinity.nodeAffinity.requiredDuringSchedulingIgnoredDuringExecution' >/dev/null || fail "cache has no required node affinity"
rollout_ok cache ml || fail "Deployment cache is not fully rolled out"
for p in $(live_pods cache ml); do
    n=$(kubectl get pod "$p" -n ml -o jsonpath='{.spec.nodeName}'); [[ $n == cluster1-worker ]] || fail "Pod $p runs on $n"
done

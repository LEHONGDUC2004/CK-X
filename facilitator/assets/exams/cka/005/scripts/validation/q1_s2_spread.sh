#!/bin/bash
. "$(dirname "$0")/_lib.sh"
kubectl get deploy web-ha -n ha1 -o json 2>/dev/null | ckx_jq -e '.spec.template.spec.affinity.podAntiAffinity.requiredDuringSchedulingIgnoredDuringExecution' >/dev/null || fail "web-ha has no required anti-affinity"
rollout_ok web-ha ha1 || fail "web-ha is not fully rolled out"
n=$(for p in $(live_pods web-ha ha1); do kubectl get pod $p -n ha1 -o jsonpath='{.spec.nodeName}{"\n"}'; done | sort -u | wc -l)
[[ $n == 2 ]] || fail "the Pods of web-ha share a node"

#!/bin/bash
. "$(dirname "$0")/_lib.sh"
d=$(kubectl get deploy app -n appcfg -o json 2>/dev/null) || fail "Deployment app not found in namespace appcfg"
jq -e 'any(.spec.template.spec.containers[] | select(.name=="app") | .env[]?; .name=="FEATURE_X" and .valueFrom.configMapKeyRef.name=="feature-flags" and .valueFrom.configMapKeyRef.key=="FEATURE_X" and .valueFrom.configMapKeyRef.optional==true)' <<<"$d" >/dev/null \
    || fail "FEATURE_X does not refer to key FEATURE_X of ConfigMap feature-flags as optional"
kubectl get configmap feature-flags -n appcfg >/dev/null 2>&1 && fail "ConfigMap feature-flags must not be created"
rollout_ok app appcfg || fail "Deployment app is not fully rolled out"
p=$(live_pods app appcfg | head -1)
kubectl exec "$p" -n appcfg -c app -- cat /etc/app/app.properties 2>/dev/null | grep -q 'port=8080' || fail "/etc/app/app.properties is missing in Pod $p"

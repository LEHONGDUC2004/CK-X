#!/bin/bash
. "$(dirname "$0")/_lib.sh"
d=$(kubectl get deploy checkout-green -n checkout -o json 2>/dev/null) || fail "Deployment checkout-green not found in namespace checkout"
keys=$(kubectl get configmap green-conf -n checkout -o json 2>/dev/null | jq -c '.data|keys') || fail "ConfigMap green-conf not found"
jq -e --argjson k "$keys" 'any(.spec.template.spec.volumes[]?; .configMap.name=="green-conf" and all(.configMap.items[]?; .key as $x | $k | index($x)))' <<<"$d" >/dev/null \
    || fail "checkout-green does not mount ConfigMap green-conf with keys that exist ($keys)"
jq -e 'any(.spec.template.spec.containers[0].volumeMounts[]?; (.mountPath|rtrimstr("/"))=="/etc/nginx/conf.d")' <<<"$d" >/dev/null || fail "checkout-green no longer mounts its config at /etc/nginx/conf.d"

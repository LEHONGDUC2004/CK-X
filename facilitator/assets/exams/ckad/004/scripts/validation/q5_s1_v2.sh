#!/bin/bash
. "$(dirname "$0")/_lib.sh"
d=$(kubectl get deploy shop-v2 -n shop -o json 2>/dev/null) || fail "Deployment shop-v2 not found in namespace shop"
jq -e '.spec.template.metadata.labels.app=="shop" and .spec.template.metadata.labels.version=="v2"' <<<"$d" >/dev/null || fail "shop-v2 Pods do not have labels app=shop, version=v2"
jq -e 'any(.spec.template.spec.containers[]; .image=="nginx:1.25-alpine")' <<<"$d" >/dev/null || fail "shop-v2 does not use image nginx:1.25-alpine like shop-v1"
jq -e '[.spec.template.spec.volumes[]?.configMap.name] | index("shop-v2-html") and (index("shop-v1-html")|not)' <<<"$d" >/dev/null || fail "shop-v2 does not serve ConfigMap shop-v2-html (instead of shop-v1-html)"
jq -e '.spec.replicas==2' <<<"$d" >/dev/null || fail "shop-v2 has $(jq -r .spec.replicas <<<"$d") replicas (expected 2)"
rollout_ok shop-v2 shop || fail "Deployment shop-v2 is not fully rolled out"

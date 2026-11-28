#!/bin/bash
. "$(dirname "$0")/_lib.sh"
s=$(kubectl get svc cache -n kv4 -o json 2>/dev/null) || fail "Service cache not found in namespace kv4"
jq -e '.spec.clusterIP=="None" and .spec.selector.app=="cache" and any(.spec.ports[]; .port==6379)' <<<"$s" >/dev/null || fail "cache is not a headless Service on 6379 for app=cache"

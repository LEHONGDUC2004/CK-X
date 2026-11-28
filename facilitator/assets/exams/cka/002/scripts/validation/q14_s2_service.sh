#!/bin/bash
. "$(dirname "$0")/_lib.sh"
s=$(kubectl get svc wide -n ports14 -o json 2>/dev/null) || fail "Service wide not found in namespace ports14"
jq -e '.spec.type=="NodePort" and .spec.selector.app=="wide" and any(.spec.ports[]; .port==80 and .nodePort==32900)' <<<"$s" >/dev/null || fail "Service wide is not a NodePort with port 80 on 32900 for app=wide"

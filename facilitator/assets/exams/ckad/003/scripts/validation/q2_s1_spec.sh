#!/bin/bash
. "$(dirname "$0")/_lib.sh"
s=$(kubectl get sts kv -n kvstore -o json 2>/dev/null | jq -r '"\(.spec.serviceName)|\(.spec.replicas)|\([.spec.volumeClaimTemplates[]? | select(.metadata.name=="data") | .spec.resources.requests.storage][0])"') || fail "StatefulSet kv not found in namespace kvstore"
[[ $s == 'kv|3|100Mi' ]] || fail "StatefulSet kv serviceName|replicas|data size = $s (expected: kv|3|100Mi)"
c=$(kubectl get svc kv -n kvstore -o jsonpath='{.spec.clusterIP}' 2>/dev/null)
[[ $c == None ]] || fail "Service kv is not headless (clusterIP: ${c:-missing})"

#!/bin/bash
. "$(dirname "$0")/_lib.sh"
s=$(kubectl get sts kv -n kvstore -o json 2>/dev/null | jq -r '"\(.spec.serviceName)|\(.spec.replicas)|\([.spec.volumeClaimTemplates[]? | select(.metadata.name=="data") | .spec.resources.requests.storage][0])"') || fail "StatefulSet kv not found in namespace kvstore"
[[ $s == 'kv|3|100Mi' ]] || fail "StatefulSet kv serviceName|replicas|data size = $s (expected: kv|3|100Mi)"
jq -e '.spec.template.metadata.labels.app=="kv"
  and any(.spec.template.spec.containers[]; .image=="nginx:1.25-alpine" and any(.volumeMounts[]?; .name=="data" and (.mountPath|rtrimstr("/"))=="/usr/share/nginx/html"))
  and any(.spec.volumeClaimTemplates[]; .metadata.name=="data" and .spec.storageClassName=="standard" and .spec.accessModes==["ReadWriteOnce"])' \
  <<<"$(kubectl get sts kv -n kvstore -o json)" >/dev/null || fail "StatefulSet kv needs label app=kv, nginx:1.25-alpine with data mounted at /usr/share/nginx/html, and a ReadWriteOnce data claim of StorageClass standard"
[[ $(kubectl get svc kv -n kvstore -o jsonpath='{.spec.selector.app}|{.spec.ports[*].port}' 2>/dev/null) == 'kv|80' ]] || fail "Service kv must select app=kv on port 80"
c=$(kubectl get svc kv -n kvstore -o jsonpath='{.spec.clusterIP}' 2>/dev/null)
[[ $c == None ]] || fail "Service kv is not headless (clusterIP: ${c:-missing})"

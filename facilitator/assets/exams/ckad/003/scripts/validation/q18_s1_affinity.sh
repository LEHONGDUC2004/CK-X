#!/bin/bash
. "$(dirname "$0")/_lib.sh"
s=$(kubectl get svc chat -n chat -o jsonpath='{.spec.type}|{.spec.ports[0].port}|{.spec.sessionAffinity}' 2>/dev/null) || fail "Service chat not found in namespace chat"
[[ $s == 'ClusterIP|80|ClientIP' ]] || fail "Service chat type|port|sessionAffinity = $s (expected: ClusterIP|80|ClientIP)"
for _ in $(seq 1 10); do
    [[ $(kubectl get endpointslices -n chat -l kubernetes.io/service-name=chat -o json | jq '[.items[].endpoints[]? | select(.conditions.ready)] | length') == 3 ]] && exit 0
    sleep 3
done
fail "Service chat does not have the 3 chat Pods as endpoints"

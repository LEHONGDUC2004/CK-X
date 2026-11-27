#!/bin/bash
. "$(dirname "$0")/_lib.sh"
s=$(kubectl get svc store-np -n store -o jsonpath='{.spec.type}|{.spec.ports[0].port}|{.spec.ports[0].nodePort}' 2>/dev/null) || fail "Service store-np not found in namespace store"
[[ $s == 'NodePort|80|30080' ]] || fail "Service store-np type|port|nodePort = $s (expected: NodePort|80|30080)"

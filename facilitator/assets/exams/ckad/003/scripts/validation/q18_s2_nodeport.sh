#!/bin/bash
. "$(dirname "$0")/_lib.sh"
s=$(kubectl get svc chat-np -n chat -o jsonpath='{.spec.type}|{.spec.ports[0].port}|{.spec.ports[0].nodePort}' 2>/dev/null) || fail "Service chat-np not found in namespace chat"
[[ $s == 'NodePort|80|30180' ]] || fail "Service chat-np type|port|nodePort = $s (expected: NodePort|80|30180)"

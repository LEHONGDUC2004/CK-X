#!/bin/bash
. "$(dirname "$0")/_lib.sh"
pod_ready resolver dns12 || fail "Pod resolver is not running in namespace dns12"
r=$(kubectl exec resolver -n dns12 -- cat /etc/resolv.conf 2>/dev/null | grep -v '^#' | grep -v '^$' | tr -s ' ' | sort | tr '\n' '|')
[[ $r == "nameserver 10.96.0.10|options ndots:2|search dns12.svc.cluster.local svc.cluster.local corp.internal|" ]] || fail "resolv.conf of resolver is: $r"

#!/bin/bash
. "$(dirname "$0")/_lib.sh"
s=$(kubectl get svc web-np -n nodeport -o json 2>/dev/null) || fail "Service web-np not found in namespace nodeport"
jq -e '.spec.type=="NodePort" and any(.spec.ports[]; .port==80 and .nodePort==30111)' <<<"$s" >/dev/null || fail "web-np is not a NodePort Service with port 80 on node port 30111"
for _ in $(seq 1 10); do n=$(kubectl get endpoints web-np -n nodeport -o json | jq '[.subsets[]?.addresses[]?] | length'); [[ $n == 2 ]] && exit 0; sleep 3; done
fail "web-np has $n endpoints (expected the 2 web Pods)"

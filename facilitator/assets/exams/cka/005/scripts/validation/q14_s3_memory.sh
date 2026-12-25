#!/bin/bash
. "$(dirname "$0")/_lib.sh"
m=$(kubectl -n kube-system get deploy coredns -o jsonpath='{.spec.template.spec.containers[0].resources.limits.memory}')
mi=$(awk -v m="$m" 'BEGIN{ if (m=="") print 99999; else if (m ~ /Mi$/) print m+0; else if (m ~ /Gi$/) print (m+0)*1024; else if (m ~ /Ki$/) print (m+0)/1024; else if (m ~ /M$/) print m*1000000/1048576; else if (m ~ /G$/) print m*1000000000/1048576; else print m/1048576 }')
[[ ${mi%.*} -ge 64 ]] || fail "CoreDNS memory limit is $m (CoreDNS cannot run with that)"
rollout_ok coredns kube-system || fail "CoreDNS is not running"

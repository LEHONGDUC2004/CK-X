#!/bin/bash
. "$(dirname "$0")/_lib.sh"
ip=$(kubectl get svc corp-dns -n corp-dns -o jsonpath='{.spec.clusterIP}')
c=$(kubectl -n kube-system get configmap coredns -o jsonpath='{.data.Corefile}')
awk '/^corp\.internal(:53)? *\{/{b=1} b' <<<"$c" | grep -qE "forward +\. +$ip" || fail "CoreDNS has no server block for corp.internal that forwards to $ip"
for _ in $(seq 1 6); do probe nslookup kubernetes.default.svc.cluster.local | grep -qE '(^|[^0-9.])10\.96\.0\.1$' && exit 0; sleep 6; done
fail "kubernetes.default.svc.cluster.local no longer resolves"

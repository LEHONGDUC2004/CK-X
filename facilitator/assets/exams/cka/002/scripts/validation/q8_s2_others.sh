#!/bin/bash
. "$(dirname "$0")/_lib.sh"
kubectl -n kube-system get configmap coredns -o jsonpath='{.data.Corefile}' | grep -q 'db.legacy.internal' || fail "CoreDNS is not configured for db.legacy.internal"
rollout_ok coredns kube-system || fail "CoreDNS is not running"
for _ in $(seq 1 6); do
    r=$(probe nslookup kubernetes.default.svc.cluster.local); grep -qE '(^|[^0-9.])10\.96\.0\.1$' <<<"$r" && exit 0; sleep 6
done
fail "kubernetes.default.svc.cluster.local no longer resolves"

#!/bin/bash
. "$(dirname "$0")/_lib.sh"
kubectl get ingress multi -n multi >/dev/null 2>&1 || fail "Ingress multi not found in namespace multi"
for _ in $(seq 1 6); do
    r=$(probe curl -s -m 5 -H 'Host: admin.local' http://ingress-nginx-controller.ingress-nginx.svc.cluster.local/dashboard/settings)
    [[ $r == fallback-ok ]] && exit 0
    sleep 3
done
fail "http://admin.local/dashboard/settings through the Ingress returns '$r' (expected: fallback-ok)"

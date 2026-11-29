#!/bin/bash
. "$(dirname "$0")/_lib.sh"
kubectl get ingress blog -n blog >/dev/null 2>&1 || fail "Ingress blog not found in namespace blog"
for _ in $(seq 1 6); do
    r=$(probe curl -s -m 5 -H 'Host: blog.local' http://ingress-nginx-controller.ingress-nginx.svc.cluster.local/); rc=$?
    [[ $rc == 2 ]] && fail "check pod could not run"
    [[ $r == blog-home ]] && exit 0; sleep 3
done
fail "http://blog.local/ through the Ingress returns '$r' (expected blog-home)"

#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
ok(){ echo "OK: $*"; exit 0; }
fail(){ echo "ERR: $*"; exit 1; }
kubectl -n prod exec deploy/client -- nslookup public-web.public.svc.cluster.local >/dev/null 2>&1 || fail "DNS lookup blocked"
kubectl -n prod exec deploy/client -- wget -qO- -T 3 http://public-web.public >/dev/null 2>&1 && fail "egress to public-web still allowed"
ok "DNS ok, egress blocked"

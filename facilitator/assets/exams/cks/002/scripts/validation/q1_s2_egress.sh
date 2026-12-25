#!/bin/bash
. "$(dirname "$0")/_lib.sh"
ip=$(kubectl -n public get svc public-web -o jsonpath='{.spec.clusterIP}' 2>/dev/null)
[ -n "$ip" ] || fail "Service public-web missing"
o=$(kubectl -n prod exec deploy/client -- nslookup public-web.public.svc.cluster.local 2>&1)
echo "$o" | grep -q "$ip" || fail "DNS lookup from prod does not work: $o"
kubectl -n prod exec deploy/client -- wget -qO- -T 3 http://public-web.public >/dev/null 2>&1 && fail "egress from prod to public-web still allowed"
ok "DNS works, other egress blocked"

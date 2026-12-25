#!/bin/bash
. "$(dirname "$0")/_lib.sh"
# control: the probe Pod works and can reach a Service in its own namespace
kubectl -n public exec deploy/client -- wget -qO- -T 5 http://public-web >/dev/null 2>&1 || fail "probe Pod in public cannot reach public-web (cluster problem)"
kubectl -n public exec deploy/client -- wget -qO- -T 3 http://web.prod >/dev/null 2>&1 && fail "ingress to prod/web still allowed"
ok "ingress to prod blocked"

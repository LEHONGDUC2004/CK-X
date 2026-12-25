#!/bin/bash
. "$(dirname "$0")/_lib.sh"
need_corp_forward
for _ in $(seq 1 6); do probe nslookup kubernetes.default.svc.cluster.local | grep -qE '(^|[^0-9.])10\.96\.0\.1$' && exit 0; sleep 6; done
fail "kubernetes.default.svc.cluster.local no longer resolves"

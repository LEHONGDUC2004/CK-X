#!/bin/bash
. "$(dirname "$0")/_lib.sh"
for _ in $(seq 1 10); do
    r=$(probe nslookup kubernetes.default.svc.cluster.local); rc=$?
    [[ $rc == 2 ]] && fail "check pod could not run"
    grep -qE '(^|[^0-9.])10\.96\.0\.1$' <<<"$r" && exit 0; sleep 6
done
fail "kubernetes.default.svc.cluster.local does not resolve: $(tail -2 <<<"$r" | tr '\n' ' ')"

#!/bin/bash
. "$(dirname "$0")/_lib.sh"
kubectl get svc frontend -n storefront >/dev/null 2>&1 || fail "Service frontend not found in namespace storefront"
for _ in 1 2 3; do
    r=$(probe curl -s -m 5 http://frontend.storefront/); rc=$?
    [[ $rc == 2 ]] && fail "check pod could not run"
    [[ $r == frontend-ok ]] && exit 0; sleep 3
done
fail "http://frontend.storefront/ returns '$r' (expected frontend-ok)"

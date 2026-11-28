#!/bin/bash
. "$(dirname "$0")/_lib.sh"
kubectl get svc legacy-db -n legacy >/dev/null 2>&1 || fail "Service legacy-db not found in namespace legacy"
for _ in 1 2 3; do
    r=$(probe curl -s -m 5 http://legacy-db.legacy:5432/); rc=$?
    [[ $rc == 2 ]] && fail "check pod could not run"
    [[ $r == legacy-ok ]] && exit 0; sleep 3
done
fail "http://legacy-db.legacy:5432 returns '$r' (expected legacy-ok; do the endpoint ports match the Service port?)"

#!/bin/bash
. "$(dirname "$0")/_lib.sh"
kubectl get networkpolicy default-deny -n db4 >/dev/null 2>&1 || fail "NetworkPolicy default-deny not found, so db4 is not isolated"
for _ in 1 2 3; do [[ $(kubectl exec client -n app4 -- curl -s -m 5 http://db.db4:5432 2>/dev/null) == db-ok ]] && exit 0; sleep 3; done
fail "the client in namespace app4 (team=app) cannot reach db.db4:5432"

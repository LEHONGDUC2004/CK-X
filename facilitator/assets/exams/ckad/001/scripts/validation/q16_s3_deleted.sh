#!/bin/bash
. "$(dirname "$0")/_lib.sh"
kubectl get databases.stable.example.com tmp-db -n dbs-b >/dev/null 2>&1 && fail "Database tmp-db still exists"
kubectl get databases.stable.example.com users-db -n dbs-b >/dev/null 2>&1 || fail "Database users-db was deleted too"
exit 0

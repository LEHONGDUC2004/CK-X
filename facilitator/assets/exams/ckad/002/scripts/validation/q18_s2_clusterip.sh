#!/bin/bash
. "$(dirname "$0")/_lib.sh"
kubectl get svc store -n store >/dev/null 2>&1 || fail "Service store not found in namespace store"
probe curl -s -m 5 http://store.store.svc.cluster.local | grep -q 'Welcome to nginx' || fail "http://store.store does not answer with the nginx page"

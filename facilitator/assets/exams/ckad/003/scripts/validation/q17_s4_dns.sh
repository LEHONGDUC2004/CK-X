#!/bin/bash
. "$(dirname "$0")/_lib.sh"
kubectl get networkpolicy client-egress -n frontend >/dev/null 2>&1 || fail "NetworkPolicy client-egress not found in namespace frontend"
kubectl wait --for=condition=Ready pod/client -n frontend --timeout=60s >/dev/null 2>&1
kubectl exec client -n frontend -- timeout 8 nslookup api.backend.svc.cluster.local >/dev/null 2>&1 || fail "client cannot resolve DNS names"

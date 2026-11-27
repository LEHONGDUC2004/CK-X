#!/bin/bash
. "$(dirname "$0")/_lib.sh"
s=$(kubectl get svc ledger-headless -n ledger -o jsonpath='{.spec.clusterIP}|{.spec.ports[0].port}' 2>/dev/null) || fail "Service ledger-headless not found in namespace ledger"
[[ $s == 'None|80' ]] || fail "Service ledger-headless clusterIP|port = $s (expected: None|80)"

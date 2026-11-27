#!/bin/bash
. "$(dirname "$0")/_lib.sh"
t=$(kubectl get svc ledger -n ledger -o jsonpath='{.spec.ports[0].targetPort}' 2>/dev/null) || fail "Service ledger not found in namespace ledger"
[[ $t == http ]] || fail "Service ledger targetPort is '$t' (it must use the container port name)"

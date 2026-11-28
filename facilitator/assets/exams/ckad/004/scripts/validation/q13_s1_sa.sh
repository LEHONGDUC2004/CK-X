#!/bin/bash
. "$(dirname "$0")/_lib.sh"
kubectl get serviceaccount deployer -n apps >/dev/null 2>&1 || fail "ServiceAccount deployer not found in namespace apps"

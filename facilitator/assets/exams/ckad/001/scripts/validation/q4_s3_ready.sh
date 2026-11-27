#!/bin/bash
. "$(dirname "$0")/_lib.sh"
kubectl get pod legacy -n adapter >/dev/null 2>&1 || fail "Pod legacy not found in namespace adapter"
pod_ready legacy adapter || fail "Pod legacy is not Ready"
kubectl get pod legacy -n adapter -o json | jq -e '[.status.containerStatuses[]?, (.status.initContainerStatuses[]? | select(.started))] | any(.name=="formatter" and .ready)' >/dev/null || fail "Container formatter is not running in Pod legacy"

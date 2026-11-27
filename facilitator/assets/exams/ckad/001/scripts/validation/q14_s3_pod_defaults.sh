#!/bin/bash
. "$(dirname "$0")/_lib.sh"
r=$(kubectl get pod probe -n team -o json 2>/dev/null | jq -r '.spec.containers[0].resources | "\(.requests.cpu)|\(.requests.memory)|\(.limits.cpu)|\(.limits.memory)"') || fail "Pod probe not found in namespace team"
[[ $r == '100m|64Mi|200m|128Mi' ]] || fail "Pod probe resources = $r (expected the LimitRange defaults 100m|64Mi|200m|128Mi)"
pod_ready probe team || fail "Pod probe is not running"

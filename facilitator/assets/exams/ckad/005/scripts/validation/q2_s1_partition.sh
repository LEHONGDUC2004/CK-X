#!/bin/bash
. "$(dirname "$0")/_lib.sh"
s=$(kubectl get sts ledger -n ledger -o json 2>/dev/null) || fail "StatefulSet ledger not found in namespace ledger"
jq -e '(.spec.updateStrategy.type // "RollingUpdate")=="RollingUpdate" and .spec.updateStrategy.rollingUpdate.partition==2' <<<"$s" >/dev/null \
    || fail "updateStrategy is $(jq -c .spec.updateStrategy <<<"$s") (expected a RollingUpdate partitioned at 2)"
jq -e '.spec.template.spec.containers[0].image=="nginx:1.26-alpine"' <<<"$s" >/dev/null || fail "StatefulSet ledger template does not use nginx:1.26-alpine"

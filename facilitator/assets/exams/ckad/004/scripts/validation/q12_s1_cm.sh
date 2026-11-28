#!/bin/bash
. "$(dirname "$0")/_lib.sh"
c=$(kubectl get configmap gateway-conf -n gateway -o json 2>/dev/null) || fail "ConfigMap gateway-conf not found in namespace gateway"
[[ $(jq -r '.data["default.conf"] // empty' <<<"$c") == "$(cat /opt/course/12/default.conf)" ]] || fail "ConfigMap gateway-conf has no key default.conf with the content of /opt/course/12/default.conf"

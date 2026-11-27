#!/bin/bash
. "$(dirname "$0")/_lib.sh"
v=$(kubectl get cm billing-config -n billing -o json 2>/dev/null | jq -r '.data["app.properties"] // empty') || fail "ConfigMap billing-config not found in namespace billing"
[[ -n $v ]] || fail "ConfigMap billing-config has no key app.properties"
[[ $v == "$(cat /opt/course/12/app.properties)" ]] || fail "Key app.properties of ConfigMap billing-config differs from /opt/course/12/app.properties"

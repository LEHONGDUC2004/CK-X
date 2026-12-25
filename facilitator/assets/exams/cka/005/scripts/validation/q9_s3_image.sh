#!/bin/bash
. "$(dirname "$0")/_lib.sh"
i=$(kubectl get deploy reports -n reports9 -o jsonpath='{.spec.template.spec.containers[0].image}' 2>/dev/null)
[[ ${i#docker.io/library/} == nginx:1.25-alpine ]] || fail "reports uses image '$i'"

#!/bin/bash
. "$(dirname "$0")/_lib.sh"
[[ $(kubectl get deploy web -n roll8 -o jsonpath='{.spec.template.spec.containers[0].image}' 2>/dev/null) == nginx:1.27-alpine ]] || fail "web does not use nginx:1.27-alpine"

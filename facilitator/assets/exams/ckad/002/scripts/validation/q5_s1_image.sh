#!/bin/bash
. "$(dirname "$0")/_lib.sh"
img=$(kubectl get deploy api -n api -o jsonpath='{.spec.template.spec.containers[?(@.name=="api")].image}' 2>/dev/null) || fail "Deployment api not found in namespace api"
[[ $img == nginx:1.25-alpine ]] || fail "Deployment api uses image $img (expected the revision with nginx:1.25-alpine)"

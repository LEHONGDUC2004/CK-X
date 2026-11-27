#!/bin/bash
. "$(dirname "$0")/_lib.sh"
img=$(kubectl get deploy inventory -n inv-prod -o jsonpath='{.spec.template.spec.containers[0].image}' 2>/dev/null) || fail "Deployment inventory not found in namespace inv-prod"
[[ $img == nginx:1.26-alpine ]] || fail "Deployment inventory uses image $img (expected: nginx:1.26-alpine)"

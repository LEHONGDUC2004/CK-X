#!/bin/bash
. "$(dirname "$0")/_lib.sh"
s=$(kubectl get deploy catalog -n shopfront -o json 2>/dev/null | jq -r '.spec.template.spec.containers[0] | "\(.image)|\(.resources.requests.cpu)|\(.resources.requests.memory)"') || fail "Deployment catalog not found in namespace shopfront"
[[ $s == 'nginx:1.26-alpine|50m|32Mi' ]] || fail "catalog image|cpu|memory requests = $s (expected: nginx:1.26-alpine|50m|32Mi)"

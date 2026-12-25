#!/bin/bash
. "$(dirname "$0")/_lib.sh"
i=$(kubectl get deploy -n colors -o json 2>/dev/null | jq -r '.items[] | select(.metadata.annotations["meta.helm.sh/release-name"]=="color") | .spec.template.spec.containers[0].image' | head -1)
[[ -n $i ]] || fail "no Deployment of release color in namespace colors"
[[ $i == nginx:1.25-alpine ]] || fail "release color runs image $i (expected nginx:1.25-alpine)"

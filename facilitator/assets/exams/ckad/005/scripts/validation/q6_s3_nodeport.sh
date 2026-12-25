#!/bin/bash
. "$(dirname "$0")/_lib.sh"
t=$(kubectl get svc -n colors -o json 2>/dev/null | jq -r '.items[] | select(.metadata.annotations["meta.helm.sh/release-name"]=="color") | .spec.type' | head -1)
[[ -n $t ]] || fail "no Service of release color in namespace colors"
[[ $t == NodePort ]] || fail "Service of release color has type $t (expected NodePort)"
. "$(dirname "$0")/q6_lib.sh"
[[ $(rerender NodePort ClusterIP Service .spec.type) == ClusterIP ]] || fail "the Service type does not come from the chart's values.yaml"

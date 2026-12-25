#!/bin/bash
. "$(dirname "$0")/_lib.sh"
as=system:serviceaccount:cicd:ci-bot
can() { kubectl auth can-i "$@" --as=$as 2>/dev/null; }
for spec in "patch deployments -n default" "get nodes" "get secrets -n cicd" "get pods -n cicd" "delete pods -n kube-system"; do
  [[ $(can $spec) == no ]] || fail "ci-bot can still: $spec"
done
exit 0

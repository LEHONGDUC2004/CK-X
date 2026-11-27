#!/bin/bash
. "$(dirname "$0")/_lib.sh"
rollout_ok logger logging || fail "Deployment logger rollout is not complete"
n=$(kubectl get deploy logger -n logging -o json | jq '[.spec.template.spec.containers[]?, (.spec.template.spec.initContainers[]? | select(.restartPolicy=="Always"))] | length')
[[ $n -ge 2 ]] || fail "Deployment logger runs only $n container(s)"

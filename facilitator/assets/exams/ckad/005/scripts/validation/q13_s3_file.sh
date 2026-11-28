#!/bin/bash
. "$(dirname "$0")/_lib.sh"
[[ $(kubectl get limitrange limits -n batch-limits -o json 2>/dev/null | jq -c .spec) == "$(cat /var/lib/ckx/q13-limits.json)" ]] || fail "LimitRange limits was changed or deleted"
kubectl get pod batch-runner -n batch-limits >/dev/null 2>&1 || fail "Pod batch-runner not found in namespace batch-limits"
o=$(kubectl create --dry-run=client -o json -f /opt/course/13/pod.yaml 2>/dev/null) || fail "/opt/course/13/pod.yaml is not a valid manifest"
jq -e '.kind=="Pod" and .metadata.name=="batch-runner"' <<<"$o" >/dev/null || fail "/opt/course/13/pod.yaml no longer describes Pod batch-runner"
# the server accepts the file as a no-op only if it matches the running Pod (resources are immutable)
kubectl apply --dry-run=server -f /opt/course/13/pod.yaml >/dev/null 2>&1 || fail "/opt/course/13/pod.yaml does not match the running Pod batch-runner"

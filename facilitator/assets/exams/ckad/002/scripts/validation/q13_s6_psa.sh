#!/bin/bash
. "$(dirname "$0")/_lib.sh"
l=$(kubectl get ns vault -o json 2>/dev/null) || fail "Namespace vault not found"
e=$(jq -r '.metadata.labels["pod-security.kubernetes.io/enforce"] // ""' <<<"$l")
[[ $e == restricted ]] || fail "Namespace vault has pod-security.kubernetes.io/enforce='$e' (expected: restricted)"
v=$(jq -r '.metadata.labels["pod-security.kubernetes.io/enforce-version"] // "latest"' <<<"$l")
[[ $v == latest ]] || fail "Namespace vault enforces version '$v' (expected: latest)"
[[ -n $(live_pods vault-agent vault) ]] || fail "Deployment vault-agent has no Pod"
# A server-side dry-run that changes the policy makes PodSecurity warn about every existing Pod that breaks it
# (an unchanged label is not re-evaluated, so pin the version to the cluster's). Retry: old Pods may still be terminating.
sv=$(kubectl version -o json 2>/dev/null | jq -r '.serverVersion | "v\(.major).\(.minor | sub("[^0-9]"; ""))"')
for _ in $(seq 1 20); do
    w=$(kubectl label ns vault pod-security.kubernetes.io/enforce=restricted "pod-security.kubernetes.io/enforce-version=$sv" --overwrite --dry-run=server 2>&1 >/dev/null)
    [[ $w != *Warning* ]] && exit 0
    sleep 3
done
fail "Pods in namespace vault break the restricted standard: ${w//$'\n'/ | }"

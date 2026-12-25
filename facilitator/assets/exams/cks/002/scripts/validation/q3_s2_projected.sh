#!/bin/bash
. "$(dirname "$0")/_lib.sh"
j=$(kubectl -n monitoring get deploy stats-monitor -o json 2>/dev/null) || fail "Deployment stats-monitor missing"
echo "$j" | jq -e '.spec.template.spec.volumes[]? | select(.name=="token") | .projected.sources[]? | select(.serviceAccountToken != null)' >/dev/null || fail "projected volume 'token' with serviceAccountToken missing"
echo "$j" | jq -e '.spec.template.spec.containers[].volumeMounts[]? | select(.name=="token" and .readOnly==true and (.mountPath=="/var/run/secrets/kubernetes.io/serviceaccount" or .mountPath=="/var/run/secrets/kubernetes.io/serviceaccount/token"))' >/dev/null && ok "mounted read-only" || fail "volume 'token' not mounted read-only at the serviceaccount path"

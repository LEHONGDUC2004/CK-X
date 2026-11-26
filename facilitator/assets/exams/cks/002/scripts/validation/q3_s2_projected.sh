#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
ok(){ echo "OK: $*"; exit 0; }
fail(){ echo "ERR: $*"; exit 1; }
j=$(kubectl -n monitoring get deploy stats-monitor -o json 2>/dev/null) || fail "deployment missing"
echo "$j" | jq -e '.spec.template.spec.volumes[]? | select(.name=="token") | .projected.sources[] | select(.serviceAccountToken != null)' >/dev/null || fail "projected volume token with serviceAccountToken missing"
echo "$j" | jq -e '.spec.template.spec.containers[0].volumeMounts[]? | select(.name=="token" and .readOnly==true and (.mountPath=="/var/run/secrets/kubernetes.io/serviceaccount" or .mountPath=="/var/run/secrets/kubernetes.io/serviceaccount/token"))' >/dev/null && ok "mounted read-only" || fail "token volume not mounted read-only at the serviceaccount path"

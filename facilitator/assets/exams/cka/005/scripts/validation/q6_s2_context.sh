#!/bin/bash
. "$(dirname "$0")/_lib.sh"
k=/opt/course/6/merged.kubeconfig
m=$(kubectl --kubeconfig $k config view --raw -o json 2>/dev/null) || fail "$k is not a valid kubeconfig"
jq -e '."current-context"=="ops@staging" and any(.contexts[]; .name=="ops@staging" and .context.cluster=="staging" and .context.user=="ops" and .context.namespace=="ops")' <<<"$m" >/dev/null || fail "ops@staging is not the current context for staging/ops with namespace ops"
jq -e '[.contexts[] | select(.name=="ops@staging" or .context.cluster!="staging")] | length >= 2' <<<"$m" >/dev/null || fail "the context of the ckad9999 kubeconfig is missing"

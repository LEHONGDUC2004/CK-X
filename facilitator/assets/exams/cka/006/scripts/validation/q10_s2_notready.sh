#!/bin/bash
. "$(dirname "$0")/_lib.sh"
d=$(kubectl get deploy edge -n taint10 -o json 2>/dev/null) || fail "Deployment edge not found in namespace taint10"
jq -e 'any(.spec.template.spec.tolerations[]?; .key=="node.kubernetes.io/not-ready" and .operator=="Exists" and .effect=="NoExecute" and .tolerationSeconds==60)' <<<"$d" >/dev/null || fail "edge has no NoExecute toleration for node.kubernetes.io/not-ready with tolerationSeconds 60"
rollout_ok edge taint10 || fail "Deployment edge is not running"

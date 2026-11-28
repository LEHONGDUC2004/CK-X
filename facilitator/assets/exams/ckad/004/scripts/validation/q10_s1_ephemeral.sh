#!/bin/bash
. "$(dirname "$0")/_lib.sh"
p=$(kubectl get pod vault-agent -n debugging -o json 2>/dev/null) || fail "Pod vault-agent not found in namespace debugging"
[[ $(jq -r .metadata.uid <<<"$p") == "$(cat /var/lib/ckx/q10.uid 2>/dev/null)" ]] || fail "Pod vault-agent was replaced (it is not the original Pod)"
jq -e 'any(.spec.ephemeralContainers[]?; .name=="debugger" and .image=="busybox:1.36")' <<<"$p" >/dev/null || fail "Pod vault-agent has no ephemeral container debugger with image busybox:1.36"

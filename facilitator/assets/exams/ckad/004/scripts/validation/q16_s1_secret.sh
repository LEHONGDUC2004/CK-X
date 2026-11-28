#!/bin/bash
. "$(dirname "$0")/_lib.sh"
s=$(kubectl get secret regcred -n private -o json 2>/dev/null) || fail "Secret regcred not found in namespace private"
jq -e '.type=="kubernetes.io/dockerconfigjson"' <<<"$s" >/dev/null || fail "Secret regcred has type $(jq -r .type <<<"$s")"
a=$(jq -r '.data[".dockerconfigjson"] | @base64d | fromjson | .auths["registry.local:5000"] // empty' <<<"$s" 2>/dev/null)
[[ -n $a ]] || fail "Secret regcred has no credentials for registry.local:5000"
jq -e '(.username=="puller" and .password=="p4ss-2026") or ((.auth // "" | @base64d)=="puller:p4ss-2026")' <<<"$a" >/dev/null || fail "credentials for registry.local:5000 are not puller / p4ss-2026"

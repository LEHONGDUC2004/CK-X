#!/bin/bash
. "$(dirname "$0")/_lib.sh"
f=/etc/kubernetes/enc/encryption.yaml
node-exec cluster2-control-plane "grep -q -- '- --encryption-provider-config=$f\$' /etc/kubernetes/manifests/kube-apiserver.yaml" || fail "kube-apiserver does not use --encryption-provider-config=$f"
c=$(node-exec cluster2-control-plane "cat $f 2>/dev/null")
[ -n "$c" ] || fail "$f missing"
j=$(yq -o json . <<<"$c" 2>/dev/null)
ckx_jq -e '.kind == "EncryptionConfiguration"' <<<"$j" >/dev/null 2>&1 || fail "not an EncryptionConfiguration"
ckx_jq -e '.resources[0].resources | index("secrets")' <<<"$j" >/dev/null 2>&1 || fail "secrets not configured"
ckx_jq -e '.resources[0].providers[0].aescbc.keys[0] | .name == "key1" and .secret == "MTIzNDU2Nzg5MDEyMzQ1Njc4OTAxMjM0NTY3ODkwMTI="' <<<"$j" >/dev/null 2>&1 || fail "aescbc must be the first provider with key1 and the given secret"
ckx_jq -e 'any(.resources[0].providers[]; has("identity"))' <<<"$j" >/dev/null 2>&1 || fail "identity provider missing (existing data would become unreadable)"
ok "encryption config ok"

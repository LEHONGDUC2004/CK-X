#!/bin/bash
. "$(dirname "$0")/_lib.sh"
d=$(kubectl get deploy vault-client -n vault-demo -o json 2>/dev/null) || fail "Deployment vault-client not found in namespace vault-demo"
jq -e '.spec.template.spec as $p
  | [$p.volumes[]? | select(any(.projected.sources[]?; .serviceAccountToken.audience=="vault" and .serviceAccountToken.expirationSeconds==3600 and .serviceAccountToken.path=="token")) | .name] as $v
  | any($p.containers[0].volumeMounts[]?; (.mountPath|rtrimstr("/"))=="/var/run/vault" and (.name as $m | any($v[]; .==$m)))' <<<"$d" >/dev/null || fail "No projected token (audience vault, 3600s, path token) mounted at /var/run/vault"

#!/bin/bash
. "$(dirname "$0")/_lib.sh"
d=$(kubectl get deploy vault-client -n vault-demo -o json 2>/dev/null) || fail "Deployment vault-client not found in namespace vault-demo"
jq -e '.spec.template.spec as $p
  | [$p.volumes[]? | .name as $n | .projected.sources[]?.serviceAccountToken | select(.audience?=="vault" and .expirationSeconds==3600) | {n: $n, path}] as $t
  | any($p.containers[0].volumeMounts[]?; . as $m | $m.subPath == null and $m.subPathExpr == null
      and any($t[]; .n == $m.name and ($m.mountPath|rtrimstr("/")) + "/" + .path == "/var/run/vault/token"))' <<<"$d" >/dev/null || fail "No projected token (audience vault, 3600s) mounted as /var/run/vault/token"

#!/bin/bash
. "$(dirname "$0")/_lib.sh"
d=$(kubectl get deploy migrator -n migrate -o json 2>/dev/null) || fail "Deployment migrator not found in namespace migrate"
jq -e '[.spec.template.spec.initContainers[]?.name]==["wait-db","migrate"]' <<<"$d" >/dev/null || fail "init containers are $(jq -c '[.spec.template.spec.initContainers[]?.name]' <<<"$d") (expected [wait-db, migrate])"
jq -e 'any(.spec.template.spec.volumes[]?; .name=="work" and .emptyDir.medium=="Memory" and .emptyDir.sizeLimit=="16Mi")' <<<"$d" >/dev/null || fail "volume work is not an emptyDir in memory limited to 16Mi"
jq -e 'any(.spec.template.spec.containers[]; .name=="web" and any(.volumeMounts[]?; .name=="work" and (.mountPath|rtrimstr("/"))=="/usr/share/nginx/html"))' <<<"$d" >/dev/null || fail "container web does not serve volume work from /usr/share/nginx/html"

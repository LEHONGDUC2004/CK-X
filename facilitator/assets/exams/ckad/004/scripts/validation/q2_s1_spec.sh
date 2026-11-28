#!/bin/bash
. "$(dirname "$0")/_lib.sh"
d=$(kubectl get deploy docs -n docs -o json 2>/dev/null) || fail "Deployment docs not found in namespace docs"
jq -e '.spec.replicas==2' <<<"$d" >/dev/null || fail "Deployment docs has $(jq -r .spec.replicas <<<"$d") replicas (expected 2)"
t='.spec.template.spec'
jq -e "any($t.volumes[]?; .name==\"html\" and has(\"emptyDir\"))" <<<"$d" >/dev/null || fail "no emptyDir volume named html"
jq -e "any($t.initContainers[]?; .name==\"render\" and .image==\"busybox:1.36\" and any(.volumeMounts[]?; .name==\"html\"))" <<<"$d" >/dev/null || fail "no init container render (busybox:1.36) mounting volume html"
jq -e "any($t.initContainers[]? | select(.name==\"render\") | .env[]?; .name==\"POD_NAME\" and .valueFrom.fieldRef.fieldPath==\"metadata.name\")" <<<"$d" >/dev/null || fail "init container render has no env POD_NAME from fieldRef metadata.name"
jq -e "any($t.containers[]; .name==\"web\" and .image==\"nginx:1.25-alpine\" and any(.volumeMounts[]?; .name==\"html\" and (.mountPath|rtrimstr(\"/\"))==\"/usr/share/nginx/html\"))" <<<"$d" >/dev/null || fail "container web (nginx:1.25-alpine) does not mount html at /usr/share/nginx/html"

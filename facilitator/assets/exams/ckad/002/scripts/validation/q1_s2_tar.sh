#!/bin/bash
. "$(dirname "$0")/_lib.sh"
f=/opt/course/1/sun-cipher.tar
[[ -s $f ]] || fail "$f not found"
tags=$( { tar -xOf "$f" manifest.json 2>/dev/null | jq -r '.[].RepoTags[]?'; tar -xOf "$f" index.json 2>/dev/null | jq -r '.manifests[].annotations["io.containerd.image.name"]?'; } 2>/dev/null)
grep -Eq '(^|/)sun-cipher:v1$' <<<"$tags" || fail "$f does not contain image sun-cipher:v1 (found: ${tags//$'\n'/ })"

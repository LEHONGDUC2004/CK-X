#!/bin/bash
. "$(dirname "$0")/_lib.sh"
f=/opt/course/1/report-gen.tar
[[ -s $f ]] || fail "$f not found"
tags=$( { tar -xOf "$f" manifest.json 2>/dev/null | jq -r '.[].RepoTags[]?'; tar -xOf "$f" index.json 2>/dev/null | jq -r '.manifests[].annotations["io.containerd.image.name"]?'; } 2>/dev/null)
for t in report-gen:2.1 report-gen:latest; do
    grep -Eq "(^|/)$t\$" <<<"$tags" || fail "$f does not contain $t"
done

#!/bin/bash
. "$(dirname "$0")/_lib.sh"
f=/opt/course/8/versions.txt
[[ -s $f ]] || fail "$f not found"
for v in 1.0.0 1.1.0 1.2.0; do grep -qw "$v" "$f" || fail "$f does not list version $v"; done

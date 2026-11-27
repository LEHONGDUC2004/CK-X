#!/bin/bash
. "$(dirname "$0")/_lib.sh"
f=/opt/course/10/top.txt
[[ -s $f ]] || fail "$f not found"
head -1 "$f" | grep -q 'MEMORY' || fail "$f does not look like kubectl top output (no MEMORY column)"
for p in fridge sink stove mixer; do
    awk '{print $1}' "$f" | grep -qx "$p" || fail "$f does not list Pod $p"
done

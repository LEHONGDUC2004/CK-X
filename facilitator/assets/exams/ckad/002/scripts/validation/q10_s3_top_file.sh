#!/bin/bash
. "$(dirname "$0")/_lib.sh"
f=/opt/course/10/top.txt
[[ -s $f ]] || fail "$f not found"
head -1 "$f" | grep -q 'MEMORY' || fail "$f does not look like kubectl top output (no MEMORY column)"
for p in fridge sink stove mixer; do
    awk '{print $1}' "$f" | grep -qx "$p" || fail "$f does not list Pod $p"
done
awk 'NR==1 { for (i=1;i<=NF;i++) if ($i ~ /^MEMORY/) c=i; next }
     NF { v=$c+0; if ($c ~ /Gi$/) v*=1024; if ($c ~ /Ki$/) v/=1024; if (seen && v>prev) exit 1; prev=v; seen=1 }' "$f" || fail "$f is not sorted by memory"

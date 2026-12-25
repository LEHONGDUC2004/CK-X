#!/bin/bash
. "$(dirname "$0")/_lib.sh"
f=/opt/course/11/culprit.txt; [[ -s $f ]] || fail "$f missing or empty"
v=$(sed 's/\r//; s/^ *//; s/ *$//' "$f" | grep -v '^$')
[[ $v == "system:serviceaccount:ops:metrics-sync" ]] || fail "culprit.txt contains: $v"
exit 0

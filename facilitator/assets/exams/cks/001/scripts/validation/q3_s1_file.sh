#!/bin/bash
. "$(dirname "$0")/_lib.sh"
f=/opt/course/3/violating.txt; [[ -s $f ]] || fail "$f missing or empty"
got=$(sed 's/\r//; s#^pod/##; s/^ *//; s/ *$//' "$f" | grep -v '^$' | sort -u | tr '\n' ' ')
[[ $got == "debug logsync netmon " ]] || fail "violating Pods listed: $got"
exit 0

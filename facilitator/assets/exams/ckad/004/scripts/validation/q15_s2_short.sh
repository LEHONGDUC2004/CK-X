#!/bin/bash
. "$(dirname "$0")/_lib.sh"
f=/opt/course/15/shortnames.txt
[[ -s $f ]] || fail "$f does not exist"
got=$(tr -d ' \r' < "$f" | grep -v '^$' | sort | tr '\n' ' ')
[[ $got == "wdg wid " ]] || fail "$f lists '$got' (expected the two short names, one per line)"

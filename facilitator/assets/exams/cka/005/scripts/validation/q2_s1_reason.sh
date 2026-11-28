#!/bin/bash
. "$(dirname "$0")/_lib.sh"
f=/opt/course/2/reason.txt
[[ -s $f ]] || fail "$f does not exist"
grep -qiE 'must specify (limits|requests)\.memory|failed quota' $f || fail "$f does not hold the quota error: $(head -c 120 $f)"

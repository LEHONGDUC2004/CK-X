#!/bin/bash
. "$(dirname "$0")/_lib.sh"
f=/opt/course/13/id.txt
[[ -s $f ]] || fail "$f does not exist"
grep -q 'uid=1000' $f && grep -q 'gid=3000' $f || fail "$f does not show uid=1000 gid=3000: $(head -c 100 $f)"
g=$(grep -o 'groups=[0-9,()a-z]*' $f)
[[ $g == *2000* && $g == *4000* ]] || fail "$f does not show the groups 2000 and 4000: $(head -c 100 $f)"
rollout_ok shared groups || fail "Deployment shared is not fully rolled out"

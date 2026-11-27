#!/bin/bash
. "$(dirname "$0")/_lib.sh"
f=/opt/course/6/history.txt
[[ -s $f ]] || fail "$f not found"
head -3 "$f" | grep -q 'REVISION' && [[ $(grep -cE '^[0-9]+ ' "$f") -ge 2 ]] || fail "$f does not hold the rollout history of the updated Deployment cart"

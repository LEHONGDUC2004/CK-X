#!/bin/bash
. "$(dirname "$0")/_lib.sh"
f=/opt/course/4/shards.txt
[[ -s $f ]] || fail "$f does not exist"
[[ $(grep -v '^[[:space:]]*$' "$f" | tr -d '\r') == $'shard 0\nshard 1\nshard 2' ]] || fail "$f holds '$(tr '\n' '|' < "$f")' (expected the 3 lines shard 0, shard 1, shard 2)"

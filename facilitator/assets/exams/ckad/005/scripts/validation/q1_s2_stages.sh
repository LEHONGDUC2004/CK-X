#!/bin/bash
. "$(dirname "$0")/_lib.sh"
f=/opt/course/1/site/Dockerfile
[[ -f $f ]] || fail "$f not found"
docker image inspect site:3.0 >/dev/null 2>&1 || fail "image site:3.0 not found"
[[ $(grep -ciE '^[[:space:]]*FROM[[:space:]]' "$f") -ge 2 ]] || fail "$f no longer has two stages"

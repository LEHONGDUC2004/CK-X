#!/bin/bash
. "$(dirname "$0")/_lib.sh"
c=/opt/course/6/webapp
[[ -f $c/Chart.yaml ]] || fail "$c/Chart.yaml not found"
grep -qE '^name: *webapp' $c/Chart.yaml && grep -qE '^version: *0\.1\.0' $c/Chart.yaml || fail "$c is not chart webapp 0.1.0"
v=$(helm show values $c 2>/dev/null | grep -E '^banner:' | sed -E 's/ +#.*$//; s/^banner: *//; s/^"//; s/"$//; s/^'"'"'//; s/'"'"'$//')
[[ $v == welcome ]] || fail "default value banner is '$v' (expected welcome)"

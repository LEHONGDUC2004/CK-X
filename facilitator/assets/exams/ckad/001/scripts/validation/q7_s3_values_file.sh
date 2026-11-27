#!/bin/bash
. "$(dirname "$0")/_lib.sh"
f=/opt/course/7/cache-values.yaml
[[ -s $f ]] || fail "$f not found"
grep -Eq '^replicaCount: 2$' "$f" && grep -Eq '^ +tier: cache$' "$f" || fail "$f does not hold the values of release cache"

#!/bin/bash
. "$(dirname "$0")/_lib.sh"
c=$(kubectl -n alpine get deploy alpine -o jsonpath='{range .spec.template.spec.containers[*]}{.name}={.image} {end}' 2>/dev/null)
[ "$c" = "alpine-a=alpine:3.19 alpine-c=alpine:3.22 " ] || fail "containers: $c"
rollout_ok alpine alpine && ok "$c" || fail "Deployment alpine not rolled out"

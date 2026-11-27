#!/bin/bash
. "$(dirname "$0")/_lib.sh"
s=$(docker inspect sun-cipher --format '{{.State.Running}} {{.Config.Image}}' 2>/dev/null) || fail "Container sun-cipher not found"
[[ $s == "true sun-cipher:v1" ]] || fail "Container sun-cipher: running/image = $s (expected: true sun-cipher:v1)"

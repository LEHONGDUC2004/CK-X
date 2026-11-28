#!/bin/bash
. "$(dirname "$0")/_lib.sh"
docker image inspect site:3.0 >/dev/null 2>&1 || fail "image site:3.0 not found"
c=$(docker run --rm --entrypoint cat site:3.0 /usr/share/nginx/html/index.html 2>/dev/null)
[[ $c == "site 3.0" ]] || fail "index.html in site:3.0 is '$c' (expected site 3.0)"

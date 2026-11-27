#!/bin/bash
. "$(dirname "$0")/_lib.sh"
docker image inspect inventory-api:1.0 >/dev/null 2>&1 || fail "Image inventory-api:1.0 not found"
grep -q '^COPY site/' /opt/course/1/inventory/Dockerfile && fail "The Dockerfile still copies from site/"
[[ $(docker run --rm inventory-api:1.0 cat /usr/share/nginx/html/index.html 2>/dev/null) == 'inventory api v1' ]] || fail "Image inventory-api:1.0 does not serve html/index.html"

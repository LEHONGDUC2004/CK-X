#!/bin/bash
. "$(dirname "$0")/_lib.sh"
s=$(docker image inspect report-gen:2.1 --format '{{index .Config.Labels "org.opencontainers.image.version"}}|{{range .Config.Env}}{{.}} {{end}}' 2>/dev/null) || fail "Image report-gen:2.1 not found"
[[ ${s%%|*} == 2.1 && ${s#*|} == *APP_VERSION=2.1* ]] || fail "Image report-gen:2.1 was not built with VERSION=2.1 (label|env: $s)"

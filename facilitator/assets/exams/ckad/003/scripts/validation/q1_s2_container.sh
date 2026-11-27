#!/bin/bash
. "$(dirname "$0")/_lib.sh"
s=$(docker inspect inventory --format '{{.State.Running}}|{{.Config.Image}}|{{(index (index .HostConfig.PortBindings "80/tcp") 0).HostPort}}' 2>/dev/null) || fail "Container inventory not found (or port 80 not published)"
[[ $s == 'true|inventory-api:1.0|8080' ]] || fail "Container inventory running|image|host port = $s (expected: true|inventory-api:1.0|8080)"

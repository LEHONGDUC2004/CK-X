#!/bin/bash
. "$(dirname "$0")/_lib.sh"
i=$(docker inspect site 2>/dev/null) || fail "container site not found"
jq -e '.[0].State.Running' <<<"$i" >/dev/null || fail "container site is not running"
jq -e '.[0].Config.Image=="site:3.0"' <<<"$i" >/dev/null || fail "container site does not run image site:3.0"
jq -e '.[0].HostConfig.ReadonlyRootfs' <<<"$i" >/dev/null || fail "container site does not have a read-only root filesystem"
jq -e 'any(.[0].HostConfig.PortBindings["80/tcp"][]?; .HostPort=="8081")' <<<"$i" >/dev/null || fail "container port 80 is not published on host port 8081"
sleep 2
docker inspect -f '{{.State.Running}}' site 2>/dev/null | grep -q true || fail "container site stopped"
r=$(curl -s -m 5 http://localhost:8081/)
[[ $r == "site 3.0" ]] || fail "curl localhost:8081 returns '$r' (expected site 3.0)"

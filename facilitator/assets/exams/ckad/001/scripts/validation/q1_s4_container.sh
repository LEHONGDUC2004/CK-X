#!/bin/bash
. "$(dirname "$0")/_lib.sh"
s=$(docker inspect report-gen --format '{{.State.Running}}|{{.Config.Image}}|{{.HostConfig.RestartPolicy.Name}}' 2>/dev/null) || fail "Container report-gen not found"
[[ $s == 'true|report-gen:2.1|unless-stopped' ]] || fail "Container report-gen running|image|restart = $s (expected: true|report-gen:2.1|unless-stopped)"

#!/bin/bash
r=$(node-exec cluster3-worker 'echo "$(dpkg-query -W -f="\${Status}" cri-shim 2>/dev/null) / $(systemctl is-active cri-shim) / $(systemctl is-enabled cri-shim 2>/dev/null)"')
[ "$r" = "install ok installed / active / enabled" ] && { echo "OK: cri-shim installed, running and enabled"; exit 0; }
echo "ERR: package / service state / enabled at boot = $r"; exit 1

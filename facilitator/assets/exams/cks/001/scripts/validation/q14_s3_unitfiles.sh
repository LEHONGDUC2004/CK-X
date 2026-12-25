#!/bin/bash
. "$(dirname "$0")/_lib.sh"
left=$(node-exec cluster3-worker 'for f in /etc/systemd/system/legacy-echo.socket /etc/systemd/system/legacy-echo@.service /etc/systemd/system/sockets.target.wants/legacy-echo.socket; do if [ -e "$f" ] || [ -L "$f" ]; then echo "$f"; fi; done; true')
[[ -z $left ]] || fail "unit files left: $(echo $left)"
node-exec cluster3-worker 'systemctl cat legacy-echo.socket >/dev/null 2>&1' && fail "systemd still knows legacy-echo.socket (daemon-reload missing?)"
exit 0

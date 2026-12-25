#!/bin/bash
. "$(dirname "$0")/_lib.sh"
o=$(node-exec cluster3-worker 'echo "en=$(systemctl is-enabled legacy-echo.socket 2>&1) ac=$(systemctl is-active legacy-echo.socket 2>&1)"')
[[ $o != *"en=enabled"* ]] || fail "legacy-echo.socket is still enabled ($o)"
[[ $o != *"ac=active"* && $o != *"ac=activating"* ]] || fail "legacy-echo.socket is still active ($o)"
# the unit must have been removed or disabled for real: a stopped-only unit that is still enabled was caught above
exit 0

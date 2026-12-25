#!/bin/bash
. "$(dirname "$0")/_lib.sh"
for p in debug netmon logsync; do kubectl -n legacy-apps get pod $p >/dev/null 2>&1 && fail "violating Pod $p still exists"; done
for p in web cache; do kubectl -n legacy-apps get pod $p >/dev/null 2>&1 || fail "compliant Pod $p was deleted"; done
exit 0

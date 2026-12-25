#!/bin/bash
. "$(dirname "$0")/_lib.sh"
c=$(node-exec cluster2-worker 'cat /opt/course/10/falco.log 2>/dev/null' | tr -d '\r')
[[ -n $c ]] || fail "/opt/course/10/falco.log missing or empty on cluster2-worker"
have=0
while IFS= read -r l; do
  [[ -z ${l// } ]] && continue
  [[ $l =~ PKGMGR\ time=[^\ ]+\ ns=([^\ ]+)\ pod=([^\ ]+)\ proc=([^\ ]+)\ cmd=.+ ]] || fail "line not in the required format: $l"
  [[ ${BASH_REMATCH[1]} == apps ]] || fail "line is not from namespace apps: $l"
  [[ ${BASH_REMATCH[3]} == apk && ${BASH_REMATCH[2]} == inventory-sync-* ]] && have=1
done <<<"$c"
[[ $have == 1 ]] || fail "no apk line of a Pod inventory-sync-* in the file"
exit 0

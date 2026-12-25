#!/bin/bash
. "$(dirname "$0")/_lib.sh"
rollout_ok shell-box sandbox || fail "Deployment shell-box rollout not complete (Pod not Running?)"
p=$(live_pod shell-box sandbox)
[ -n "$p" ] || fail "no Pod"
j=$(kubectl -n sandbox get pod "$p" -o json)
echo "$j" | jq -e '(.spec.containers[0].securityContext.seccompProfile // .spec.securityContext.seccompProfile) | .type == "Localhost" and .localhostProfile == "profiles/no-unshare.json"' >/dev/null || fail "Pod does not use the Localhost profile profiles/no-unshare.json"
echo "$j" | jq -e '.spec.containers[0].securityContext.capabilities.add // [] | index("SYS_ADMIN") != null' >/dev/null || fail "capability SYS_ADMIN was removed (capabilities must stay unchanged)"
echo "$j" | jq -e '.status.phase == "Running"' >/dev/null || fail "Pod is not Running"
ok "Pod runs with the Localhost profile"

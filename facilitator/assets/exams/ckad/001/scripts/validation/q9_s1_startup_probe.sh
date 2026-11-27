#!/bin/bash
. "$(dirname "$0")/_lib.sh"
p=$(kubectl get deploy slowstart -n startup -o json 2>/dev/null | jq -c '.spec.template.spec.containers[] | select(.name=="app") | .startupProbe // empty') || fail "Deployment slowstart not found in namespace startup"
[[ -n $p ]] || fail "Container app has no startupProbe"
jq -e '(.exec.command | join(" ") | test("cat /tmp/ready$")) and .periodSeconds==5 and .failureThreshold==12' <<<"$p" >/dev/null || fail "startupProbe is not exec 'cat /tmp/ready' every 5s with failureThreshold 12: $p"

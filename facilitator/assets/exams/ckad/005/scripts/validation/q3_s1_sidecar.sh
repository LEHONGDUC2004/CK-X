#!/bin/bash
. "$(dirname "$0")/_lib.sh"
d=$(kubectl get deploy app -n sidecar -o json 2>/dev/null) || fail "Deployment app not found in namespace sidecar"
jq -e 'any(.spec.template.spec.initContainers[]?; .name=="proxy" and .restartPolicy=="Always")' <<<"$d" >/dev/null || fail "proxy is not an init container with restartPolicy Always"
jq -e 'any(.spec.template.spec.containers[]; .name=="main") and (any(.spec.template.spec.containers[]; .name=="proxy")|not)' <<<"$d" >/dev/null || fail "main must stay a regular container and proxy must not be one"
c=$(jq -cS '[.spec.template.spec | (.containers + (.initContainers // []))[] | select(.name=="main" or .name=="proxy") | {(.name): [.command, .args]}] | add' <<<"$d")
[[ $c == "$(cat /var/lib/ckx/q3-cmd.json)" ]] || fail "the commands of main and proxy were changed"

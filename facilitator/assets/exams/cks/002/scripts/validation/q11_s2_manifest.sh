#!/bin/bash
. "$(dirname "$0")/_lib.sh"
f=/opt/course/11/subtle-bee/deployment.yaml
[ -f "$f" ] || fail "deployment.yaml missing"
v=$(yq '.spec.template.spec.containers[0].securityContext.privileged' "$f" 2>/dev/null)
[ "$v" = "false" ] && ok "privileged: false" || fail "privileged is '$v'"

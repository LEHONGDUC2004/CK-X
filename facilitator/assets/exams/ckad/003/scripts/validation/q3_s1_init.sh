#!/bin/bash
. "$(dirname "$0")/_lib.sh"
c=$(kubectl get deploy api -n orders -o json 2>/dev/null | jq -r '[.spec.template.spec.initContainers[]? | select(.name=="wait-for-db") | "\(.image)|\((.command // []) + (.args // []) | join(" "))"][0] // empty') || fail "Deployment api not found in namespace orders"
[[ -n $c ]] || fail "Deployment api has no initContainer wait-for-db"
tool='(^|[^A-Za-z0-9_-])(nslookup|getent|ping|nc|wget|host|dig|curl|telnet)([^A-Za-z0-9_-]|$)'
name='(^|[^A-Za-z0-9_-])db([^A-Za-z0-9_-]|$)'
[[ ${c%%|*} == busybox:1.36 && ${c#*|} =~ $tool && ${c#*|} =~ $name ]] || fail "initContainer wait-for-db does not wait for the DNS name db with busybox:1.36: $c"

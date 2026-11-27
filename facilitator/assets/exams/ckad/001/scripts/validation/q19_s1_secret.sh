#!/bin/bash
. "$(dirname "$0")/_lib.sh"
s=$(kubectl get secret secure-tls -n secure -o json 2>/dev/null) || fail "Secret secure-tls not found in namespace secure"
[[ $(jq -r .type <<<"$s") == kubernetes.io/tls ]] || fail "Secret secure-tls is not of type kubernetes.io/tls"
[[ $(jq -r '.data["tls.crt"]' <<<"$s" | base64 -d) == "$(cat /opt/course/19/tls.crt)" ]] || fail "Secret secure-tls does not hold /opt/course/19/tls.crt"

#!/bin/bash
. "$(dirname "$0")/_lib.sh"
f=/opt/course/11/subtle-bee/Dockerfile
[ -f "$f" ] || fail "Dockerfile missing"
u=$(grep -E '^USER ' "$f" | awk '{print $2}')
case "$u" in nobody|65534|nobody:nogroup|nobody:nobody|65534:65534) ok "USER $u" ;; *) fail "USER is '$u', expected the unprivileged user nobody" ;; esac

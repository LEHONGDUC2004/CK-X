#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
ok(){ echo "OK: $*"; exit 0; }
fail(){ echo "ERR: $*"; exit 1; }
f=/home/candidate/subtle-bee/Dockerfile
[ "$(wc -l < $f | tr -d ' ')" = "5" ] || fail "line count changed"
u=$(grep -E '^USER ' $f | awk '{print $2}')
case "$u" in nobody|65534|nobody:nogroup|65534:65534) ;; *) fail "USER $u" ;; esac
grep -qx 'FROM ubuntu:24.04' $f && grep -q '^ENTRYPOINT \["/usr/local/bin/app"\]' $f && ok "USER $u" || fail "other instructions modified"

#!/bin/bash
. "$(dirname "$0")/_lib.sh"
for p in web-legacy httpd-old; do
  kubectl -n scan get pod $p >/dev/null 2>&1 && fail "vulnerable Pods not handled yet"
done
for p in toolbox infra; do
  kubectl -n scan get pod $p >/dev/null 2>&1 || fail "$p was deleted but its image is clean"
done
ok "clean Pods kept"

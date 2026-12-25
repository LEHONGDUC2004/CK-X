#!/bin/bash
. "$(dirname "$0")/_lib.sh"
for p in web-legacy httpd-old; do
  kubectl -n scan get pod $p >/dev/null 2>&1 && fail "$p (HIGH/CRITICAL image) still exists"
done
ok "vulnerable Pods deleted"

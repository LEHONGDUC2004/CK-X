#!/bin/bash
. "$(dirname "$0")/_lib.sh"
out=$(node-exec cluster2-worker '
  id olduser >/dev/null 2>&1 || { echo "user olduser was deleted (it must be locked, not removed)"; exit 1; }
  st=$(passwd -S olduser | cut -d" " -f2)
  [ "$st" = "L" ] || [ "$st" = "LK" ] || { echo "password of olduser is not locked (status $st)"; exit 1; }
  sh=$(getent passwd olduser | cut -d: -f7)
  case "$sh" in /usr/sbin/nologin|/sbin/nologin|/usr/bin/false|/bin/false) ;; *) echo "shell of olduser is $sh"; exit 1 ;; esac
  echo ok')
[ "$out" = "ok" ] && ok "olduser locked with a nologin shell" || fail "$out"

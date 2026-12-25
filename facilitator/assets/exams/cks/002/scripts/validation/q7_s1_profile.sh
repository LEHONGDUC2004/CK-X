#!/bin/bash
. "$(dirname "$0")/_lib.sh"
j=$(node-exec cluster1-worker 'cat /var/lib/kubelet/seccomp/profiles/no-unshare.json 2>/dev/null')
[ -n "$j" ] || fail "profile /var/lib/kubelet/seccomp/profiles/no-unshare.json missing on cluster1-worker"
echo "$j" | jq -e . >/dev/null 2>&1 || fail "profile is not valid JSON"
echo "$j" | jq -e '
  def eff($n):
    [.syscalls[]? | select(.names | index($n)) | .action] as $a
    | if ($a | length) == 0 then .defaultAction
      elif any($a[]; test("^SCMP_ACT_(ERRNO|KILL|KILL_PROCESS|KILL_THREAD|TRAP)$")) then "SCMP_ACT_ERRNO"
      else "SCMP_ACT_ALLOW" end;
  (eff("unshare") | test("^SCMP_ACT_(ERRNO|KILL|KILL_PROCESS|KILL_THREAD|TRAP)$"))
  and (eff("mount") | test("^SCMP_ACT_(ERRNO|KILL|KILL_PROCESS|KILL_THREAD|TRAP)$"))' >/dev/null 2>&1 \
  || fail "profile does not block both unshare and mount"
ok "profile blocks unshare and mount"

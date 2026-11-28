#!/bin/bash
. "$(dirname "$0")/_lib.sh"
kubectl get resourcequota premium-pods -n prio2 >/dev/null 2>&1 || fail "ResourceQuota premium-pods not found"
kubectl -n prio2 run ckx-premium --image=busybox:1.36 --dry-run=server --overrides='{"spec":{"priorityClassName":"premium"}}' -- sleep 1 >/dev/null 2>&1 && fail "a third premium Pod is still accepted"
kubectl -n prio2 run ckx-plain --image=busybox:1.36 --dry-run=server -- sleep 1 >/dev/null 2>&1 || fail "Pods without PriorityClass premium are rejected too"
exit 0

#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
ok(){ echo "OK: $*"; exit 0; }
fail(){ echo "ERR: $*"; exit 1; }
p=$(kubectl -n priority get deploy busybox-logger -o jsonpath='{.spec.template.spec.priorityClassName}' 2>/dev/null)
[ "$p" = "high-priority" ] || fail "priorityClassName=$p"
r=$(kubectl -n priority get deploy busybox-logger -o jsonpath='{.status.updatedReplicas}/{.status.readyReplicas}/{.spec.replicas}')
[ "$r" = "1/1/1" ] || fail "rollout not complete ($r)"
pr=$(kubectl -n priority get pods -l app=busybox-logger -o json | jq -r '[.items[] | select(.metadata.deletionTimestamp==null) | .spec.priority] | unique | join(" ")')
[ "$pr" = "999999" ] && ok "pod priority $pr" || fail "pod priority=$pr"

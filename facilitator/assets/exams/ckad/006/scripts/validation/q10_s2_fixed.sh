#!/bin/bash
. "$(dirname "$0")/_lib.sh"
d=$(kubectl get deploy cache-warm -n oom -o json 2>/dev/null) || fail "Deployment cache-warm not found in namespace oom"
jq -e '.spec.template.spec.containers[0].resources | (.limits.memory|IN("128Mi","131072Ki","134217728")) and .requests=={"memory":"16Mi"}' <<<"$d" >/dev/null || fail "resources are $(jq -c .spec.template.spec.containers[0].resources <<<"$d") (expected limit 128Mi, requests unchanged)"
[[ $(jq -cS '.spec.template.spec.containers[0] | [.image,.command,.args]' <<<"$d") == "$(cat /var/lib/ckx/q10-container 2>/dev/null)" ]] || fail "the command or image of the container was changed"
rollout_ok cache-warm oom || fail "Deployment cache-warm is not fully rolled out"
p=$(live_pods cache-warm oom | head -1)
for _ in $(seq 1 10); do kubectl logs "$p" -n oom 2>/dev/null | grep -q warmed && break; sleep 3; done
[[ $(kubectl get pod "$p" -n oom -o jsonpath='{.status.containerStatuses[0].restartCount}') == 0 ]] || fail "Pod $p restarted"
kubectl logs "$p" -n oom 2>/dev/null | grep -q warmed || fail "Pod $p did not finish warming"

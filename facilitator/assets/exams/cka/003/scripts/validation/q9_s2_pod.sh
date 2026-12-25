#!/bin/bash
. "$(dirname "$0")/_lib.sh"
p=$(kubectl get pod custom -n sched9 -o json 2>/dev/null) || fail "Pod custom not found in namespace sched9"
jq -e '.spec.schedulerName=="my-scheduler"' <<<"$p" >/dev/null || fail "Pod custom does not ask for scheduler my-scheduler"
pod_ready custom sched9 || fail "Pod custom does not run"
# Events expire after 1h, so let the scheduler place a fresh Pod now.
kubectl delete pod ckx-sched -n sched9 --ignore-not-found >/dev/null 2>&1
kubectl apply -f - >/dev/null <<'YAML'
apiVersion: v1
kind: Pod
metadata: {name: ckx-sched, namespace: sched9}
spec:
  schedulerName: my-scheduler
  containers: [{name: web, image: nginx:1.25-alpine}]
YAML
kubectl wait --for=condition=PodScheduled pod/ckx-sched -n sched9 --timeout=60s >/dev/null 2>&1; rc=$?
kubectl delete pod ckx-sched -n sched9 --ignore-not-found --wait=false >/dev/null 2>&1
[[ $rc == 0 ]] || fail "my-scheduler does not schedule a new Pod"

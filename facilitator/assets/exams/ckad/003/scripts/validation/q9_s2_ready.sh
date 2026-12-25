#!/bin/bash
. "$(dirname "$0")/_lib.sh"
kubectl get deploy gateway -n gw >/dev/null 2>&1 || fail "Deployment gateway not found in namespace gw"
[[ $(kubectl get deploy gateway -n gw -o jsonpath='{.spec.template.spec.containers[0].readinessProbe.httpGet.path}:{.spec.template.spec.containers[0].readinessProbe.httpGet.port}') == /ready:8080 ]] || fail "Readiness probe is not HTTP GET /ready on port 8080"
rollout_ok gateway gw || fail "Deployment gateway Pods are not Ready"

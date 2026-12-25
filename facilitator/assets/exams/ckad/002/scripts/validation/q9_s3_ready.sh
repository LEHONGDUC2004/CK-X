#!/bin/bash
. "$(dirname "$0")/_lib.sh"
kubectl get deploy checkout -n checkout >/dev/null 2>&1 || fail "Deployment checkout not found in namespace checkout"
[[ -n $(kubectl get deploy checkout -n checkout -o jsonpath='{.spec.template.spec.containers[?(@.name=="web")].readinessProbe.httpGet}') ]] || fail "Container web has no HTTP readiness probe"
rollout_ok checkout checkout || fail "Deployment checkout Pods are not Ready ($(kubectl get deploy checkout -n checkout -o jsonpath='{.status.readyReplicas}')/2)"
[[ $(kubectl get deploy checkout -n checkout -o jsonpath='{.status.readyReplicas}') == 2 ]] || fail "Deployment checkout does not have 2 ready replicas"

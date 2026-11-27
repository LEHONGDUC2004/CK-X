#!/bin/bash
. "$(dirname "$0")/_lib.sh"
kubectl get deploy gateway -n gw >/dev/null 2>&1 || fail "Deployment gateway not found in namespace gw"
rollout_ok gateway gw || fail "Deployment gateway Pods are not Ready"

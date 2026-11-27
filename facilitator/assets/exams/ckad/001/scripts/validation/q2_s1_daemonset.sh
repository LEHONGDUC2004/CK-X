#!/bin/bash
. "$(dirname "$0")/_lib.sh"
img=$(kubectl get ds node-agent -n agents -o jsonpath='{.spec.template.spec.containers[0].image}' 2>/dev/null) || fail "DaemonSet node-agent not found in namespace agents"
[[ $img == busybox:1.36 ]] || fail "DaemonSet node-agent uses image $img (expected: busybox:1.36)"

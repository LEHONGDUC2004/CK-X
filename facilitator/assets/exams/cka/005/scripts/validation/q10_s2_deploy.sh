#!/bin/bash
. "$(dirname "$0")/_lib.sh"
d=$(kubectl get deploy legacy -n default -o json 2>/dev/null) || fail "Deployment legacy not found in namespace default"
jq -e '.spec.replicas==1 and .spec.template.metadata.labels.app=="legacy" and .spec.template.metadata.labels.tier=="old" and (.spec.template.spec.containers[0] | .image=="busybox:1.36" and any(.env[]?; .name=="MODE" and .value=="compat"))' <<<"$d" >/dev/null || fail "Deployment legacy does not run the same container, labels and env"
rollout_ok legacy default || fail "Deployment legacy is not running"
p=$(live_pods legacy default | head -1); [[ $(kubectl get pod $p -o jsonpath='{.spec.nodeName}') != *control-plane* ]] || fail "legacy runs on the control plane"

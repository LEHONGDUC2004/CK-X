#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
# The rollout to nginx:1.22 must be finished: every replica updated and available, no old Pods left
IFS='|' read -r gen obs rep cur upd avail img <<<"$(kubectl get deployment rolling-app -n pounce -o jsonpath='{.metadata.generation}|{.status.observedGeneration}|{.spec.replicas}|{.status.replicas}|{.status.updatedReplicas}|{.status.availableReplicas}|{.spec.template.spec.containers[0].image}' 2>/dev/null)"
if [ -n "$rep" ] && [ "$img" = "nginx:1.22" ] && [ "$obs" = "$gen" ] && [ "$upd" = "$rep" ] && [ "$cur" = "$rep" ] && [ "$avail" = "$rep" ]; then echo "Success: rollout to nginx:1.22 completed ($avail/$rep)"; exit 0; else echo "Error: rollout to nginx:1.22 not complete (image=$img updated=$upd total=$cur available=$avail of $rep)"; exit 1; fi

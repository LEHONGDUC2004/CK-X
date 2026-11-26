#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
# The Deployment starts unpaused, so it only counts as resumed once the update was made
v=$(kubectl get deployment rolling-app -n pounce -o jsonpath='{.spec.paused}' 2>/dev/null)
img=$(kubectl get deployment rolling-app -n pounce -o jsonpath='{.spec.template.spec.containers[0].image}' 2>/dev/null)
if [ "$v" != "true" ] && [ "$img" = "nginx:1.22" ]; then echo "Success: deployment resumed after the update"; exit 0; else echo "Error: paused='$v' image='$img', expected an unpaused deployment updated to nginx:1.22"; exit 1; fi

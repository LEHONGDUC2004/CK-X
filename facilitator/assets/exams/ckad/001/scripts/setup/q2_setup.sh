#!/bin/bash
# Q2: control-plane node is tainted; the DaemonSet must still run on every node.
kubectl delete namespace agents --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace agents >/dev/null
kubectl taint nodes -l node-role.kubernetes.io/control-plane node-role.kubernetes.io/control-plane=:NoSchedule --overwrite >/dev/null
exit 0

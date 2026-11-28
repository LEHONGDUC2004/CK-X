#!/bin/bash
# Q4: no node has label disk; empty namespace probes.
kubectl label nodes --all disk- >/dev/null 2>&1
kubectl delete namespace probes --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace probes >/dev/null
exit 0

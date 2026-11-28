#!/bin/bash
kubectl delete clusterrolebinding auditors --ignore-not-found >/dev/null 2>&1
kubectl delete clusterrole auditor --ignore-not-found >/dev/null 2>&1
exit 0

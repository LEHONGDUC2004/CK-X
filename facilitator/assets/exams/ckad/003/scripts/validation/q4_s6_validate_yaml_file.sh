#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
# setup provides the template, so check the saved manifest carries the change
if grep -Eq '^\s*activeDeadlineSeconds:\s*60\s*$' /tmp/exam/course/4/job.yaml 2>/dev/null; then
  echo "Success: job.yaml saved with activeDeadlineSeconds: 60"
  exit 0
else
  echo "Error: /tmp/exam/course/4/job.yaml not found"
  exit 1
fi

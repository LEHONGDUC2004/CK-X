#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
script_path="/tmp/exam/course/7/check.sh"
# Setup provides a TODO skeleton, so check the part no other check covers: the script stops the port-forward
if [ -f "$script_path" ] && grep -Eq '^[^#]*\bkill\b' "$script_path"; then
  echo "Success: $script_path terminates the port-forward (kill)"; exit 0
fi
echo "Error: $script_path does not terminate the port-forward process (no kill command)"; exit 1

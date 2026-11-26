#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
if ! helm status genesis-web -n nexus >/dev/null 2>&1; then
  echo "Error: helm release genesis-web not found in nexus"
  exit 1
fi
# Setup installs revision 1 with customLabel: only count it once the release was upgraded
rev=$(helm history genesis-web -n nexus --max 1 -o json 2>/dev/null | jq -r '.[-1].revision // 0')
if [ "${rev:-0}" -lt 2 ] 2>/dev/null; then echo "Error: genesis-web has not been upgraded yet (revision $rev)"; exit 1; fi
label=$(helm get values genesis-web -n nexus -a 2>/dev/null | grep -A 0 'customLabel:' | awk '{print $2}')
if [ "$label" = "initial-install" ]; then
  echo "Success: customLabel retained as initial-install"
  exit 0
fi
echo "Error: customLabel is '$label', expected initial-install"
exit 1

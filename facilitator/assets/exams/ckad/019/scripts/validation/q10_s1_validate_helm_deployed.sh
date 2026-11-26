#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
# Setup installs the release (revision 1): an upgrade makes revision >= 2
read -r rev st <<< "$(helm history battle-web -n garrison --max 1 -o json 2>/dev/null | jq -r '.[-1] | "\(.revision) \(.status)"')"
if [ "${rev:-0}" -ge 2 ] 2>/dev/null && [ "$st" = "deployed" ]; then echo "Success: helm release battle-web upgraded (revision $rev) and deployed"; exit 0; fi
echo "Error: helm release battle-web is at revision '${rev:-none}' with status '${st:-none}', expected an upgrade (revision >= 2) that is deployed"; exit 1

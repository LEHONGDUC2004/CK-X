#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
# A failed rollout keeps the old pods Running: require every replica updated (rolled back) and available
IFS='|' read -r want upd avail <<< "$(kubectl get deploy rollback-deploy -n cave -o jsonpath='{.spec.replicas}|{.status.updatedReplicas}|{.status.availableReplicas}' 2>/dev/null)"
if [ -n "$want" ] && [ "${upd:-0}" = "$want" ] && [ "${avail:-0}" = "$want" ]; then echo "Success: all $want rollback-deploy replicas are updated and available"; exit 0
else echo "Error: rollback-deploy replicas=${want:-?} updated=${upd:-0} available=${avail:-0} (rollout not healthy yet)"; exit 1; fi

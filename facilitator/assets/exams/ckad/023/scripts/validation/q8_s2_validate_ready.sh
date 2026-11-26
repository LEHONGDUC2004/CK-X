#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
CTX="${KUBE_CONTEXT:+--context=$KUBE_CONTEXT}"
# Setup's nginx:1.24 rollout is already complete: count it only for the nginx:1.25 template
img=$(kubectl $CTX -n staging get deployment rollme -o jsonpath='{.spec.template.spec.containers[0].image}' 2>/dev/null)
IFS='|' read -r want upd ready <<< "$(kubectl $CTX -n staging get deployment rollme -o jsonpath='{.spec.replicas}|{.status.updatedReplicas}|{.status.readyReplicas}' 2>/dev/null)"
if [ "$img" = "nginx:1.25" ] && [ -n "$want" ] && [ "${upd:-0}" = "$want" ] && [ "${ready:-0}" = "$want" ]; then echo "OK"; exit 0; fi
echo "ERR: image=$img replicas=${want:-?} updated=${upd:-0} ready=${ready:-0}"; exit 1

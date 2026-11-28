#!/bin/bash
. "$(dirname "$0")/_lib.sh"
p=$(kubectl get pod fast-app -n fast -o json 2>/dev/null) || fail "Pod fast-app not found in namespace fast"
jq -e 'any(.spec.volumes[]?; .persistentVolumeClaim.claimName=="fast-pvc") and any(.spec.containers[0].volumeMounts[]?; .mountPath=="/usr/share/nginx/html")' <<<"$p" >/dev/null || fail "fast-app does not mount fast-pvc at /usr/share/nginx/html"
pod_ready fast-app fast || fail "Pod fast-app is not ready"
[[ $(kubectl get pod fast-app -n fast -o jsonpath='{.spec.nodeName}') == cluster1-worker ]] || fail "fast-app does not run on cluster1-worker"
v="ckx-$RANDOM"; node-exec cluster1-worker "echo $v > /mnt/fast/ckx.txt"
[[ $(kubectl exec fast-app -n fast -- cat /usr/share/nginx/html/ckx.txt 2>/dev/null) == "$v" ]] || fail "fast-app does not see the files of /mnt/fast on cluster1-worker"

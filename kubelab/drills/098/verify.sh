#!/usr/bin/env bash
set -euo pipefail
[[ $(kubectl config current-context) == cka-drills ]] || { echo 'Cần context cka-drills'; exit 1; }
k(){ kubectl -n cka-drills "$@"; }
k get horizontalpodautoscaler/scale-web -o json | jq -e --argjson want '{"apiVersion":"autoscaling/v2","kind":"HorizontalPodAutoscaler","metadata":{"name":"scale-web"},"spec":{"scaleTargetRef":{"apiVersion":"apps/v1","kind":"Deployment","name":"web"},"minReplicas":1,"maxReplicas":4,"metrics":[{"type":"Resource","resource":{"name":"memory","target":{"type":"AverageValue","averageValue":"96Mi"}}}]}}' 'def fits($w):
 . as $got |
 if ($w|type)=="object" then (type=="object" and all($w|keys[]; . as $key | ($got|has($key)) and ($got[$key]|fits($w[$key]))))
 elif ($w|type)=="array" then (type=="array" and ($w|length)==length and
 (if all($w[];type=="string") then ($w|sort)==sort else all($w|keys[];. as $key|($got[$key]|fits($w[$key]))) end))
 else .==$w end;
fits($want) and (.metadata.deletionTimestamp==null)
' >/dev/null
echo PASS

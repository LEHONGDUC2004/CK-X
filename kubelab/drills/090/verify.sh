#!/usr/bin/env bash
set -euo pipefail
[[ $(kubectl config current-context) == cka-drills ]] || { echo 'Cần context cka-drills'; exit 1; }
k(){ kubectl -n cka-drills "$@"; }
k get cronjob/batch -o json | jq -e --argjson want '{"apiVersion":"batch/v1","kind":"CronJob","metadata":{"name":"batch"},"spec":{"jobTemplate":{"spec":{"template":{"spec":{"containers":[{"name":"task","image":"busybox:1.37","command":["echo","done"]}],"restartPolicy":"Never"}}}},"schedule":"30 2 * * *","timeZone":"Etc/UTC","successfulJobsHistoryLimit":2,"failedJobsHistoryLimit":1}}' 'def fits($w):
 . as $got |
 if ($w|type)=="object" then (type=="object" and all($w|keys[]; . as $key | ($got|has($key)) and ($got[$key]|fits($w[$key]))))
 elif ($w|type)=="array" then (type=="array" and ($w|length)==length and
 (if all($w[];type=="string") then ($w|sort)==sort else all($w|keys[];. as $key|($got[$key]|fits($w[$key]))) end))
 else .==$w end;
fits($want) and (.metadata.deletionTimestamp==null)
' >/dev/null
echo PASS

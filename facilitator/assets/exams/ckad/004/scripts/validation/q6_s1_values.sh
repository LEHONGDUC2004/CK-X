#!/bin/bash
. "$(dirname "$0")/_lib.sh"
grep -qx 'replicaCount: 4' /opt/course/6/values.yaml || fail "/opt/course/6/values.yaml was edited"
v=$(helm get values web -n web-apps -o json 2>/dev/null) || fail "release web not found in namespace web-apps"
jq -e '.replicaCount==2' <<<"$v" >/dev/null || fail "release web has replicaCount $(jq -r .replicaCount <<<"$v") (expected 2 from the command line)"
jq -e '.podLabels.tier=="frontend"' <<<"$v" >/dev/null || fail "release web does not use podLabels from /opt/course/6/values.yaml"
d=$(kubectl get deploy web-webapp -n web-apps -o json 2>/dev/null) || fail "Deployment web-webapp not found"
jq -e '.spec.replicas==2 and .spec.template.metadata.labels.tier=="frontend"' <<<"$d" >/dev/null || fail "Deployment web-webapp does not run 2 replicas with label tier=frontend"
rollout_ok web-webapp web-apps || fail "Deployment web-webapp is not fully rolled out"

#!/bin/bash
. "$(dirname "$0")/_lib.sh"
f=$(node-exec cluster3-control-plane 'grep -l "name: node-guard" /etc/kubernetes/manifests/* 2>/dev/null | head -1')
[[ -n $f ]] || fail "no static Pod manifest for node-guard on cluster3-control-plane"
m=$(node-exec cluster3-control-plane "cat $f" | yq -o=json '.' 2>/dev/null) # yq: cluster3's API server is down until Q20 is solved
[[ -n $m ]] || fail "$f is not a valid Pod manifest"
jq -e '.kind=="Pod" and .spec.priorityClassName=="system-node-critical" and (.spec.containers[0].resources | .requests.cpu=="10m" and .requests.memory=="16Mi" and .limits.memory=="32Mi")' <<<"$m" >/dev/null || fail "node-guard does not set priorityClassName and resources as asked"

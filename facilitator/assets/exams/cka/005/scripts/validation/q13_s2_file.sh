#!/bin/bash
. "$(dirname "$0")/_lib.sh"
r=$(node-exec cluster2-worker "awk '/^evictionHard:/{s=1; next} s && /^  /{gsub(/[\"\x27 ]/,\"\"); print; next} {s=0}' /var/lib/kubelet/config.yaml | sort | tr '\n' ' '")
[[ $r == *"memory.available:200Mi"* && $r == *"nodefs.available:10%"* ]] || fail "evictionHard in /var/lib/kubelet/config.yaml is '$r'"

#!/bin/bash
. "$(dirname "$0")/_lib.sh"
# the systemReserved block of the kubelet configuration, as "key:value" pairs
r=$(node-exec cluster2-worker "sed -n '/^systemReserved:/,/^[^ ]/p' /var/lib/kubelet/config.yaml | grep '^  ' | tr -d ' \"' | sort | tr '\n' ' '")
[[ $r == "cpu:500m memory:512Mi " ]] || fail "systemReserved in /var/lib/kubelet/config.yaml is '$r'"

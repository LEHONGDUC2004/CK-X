#!/bin/bash
. "$(dirname "$0")/_lib.sh"
j=$(node-exec cluster2-worker "cat /var/lib/kubelet/config.yaml" | yq -o=json '.' 2>/dev/null)
[[ -n $j ]] || fail "/var/lib/kubelet/config.yaml is not valid YAML"
jq -e 'def milli: tostring | if endswith("m") then rtrimstr("m")|tonumber else tonumber*1000 end;
    def bytes: tostring | if endswith("Ki") then (rtrimstr("Ki")|tonumber)*1024 elif endswith("Mi") then (rtrimstr("Mi")|tonumber)*1048576 elif endswith("Gi") then (rtrimstr("Gi")|tonumber)*1073741824 else tonumber end;
    .systemReserved | (.cpu|milli)==500 and (.memory|bytes)==536870912' <<<"$j" >/dev/null 2>&1 || fail "systemReserved in /var/lib/kubelet/config.yaml is $(jq -c .systemReserved <<<"$j")"

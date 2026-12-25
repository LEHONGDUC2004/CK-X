#!/bin/bash
# q13 helper: flag_ok POD_SUFFIX_NAME FLAG  -> the running (mirror) Pod spec of the component has the exact flag
. "$(dirname "$0")/_lib.sh"
wait_api || fail "API server not ready after 4 minutes"
flag_ok() {
  local pod=$1 flag=$2 i
  for i in $(seq 1 40); do
    kubectl -n kube-system get pod "$pod-cluster3-control-plane" -o json 2>/dev/null | ckx_jq -e --arg f "$flag" \
      '(.status.conditions // [] | map(select(.type=="Ready" and .status=="True")) | length > 0) and (.spec.containers[0].command | index($f) != null)' >/dev/null && return 0
    sleep 5
  done
  return 1
}

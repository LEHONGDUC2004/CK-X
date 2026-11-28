#!/bin/bash
. "$(dirname "$0")/_lib.sh"
for _ in $(seq 1 10); do
    e=$(kubectl get --raw /api/v1/nodes/cluster2-worker/proxy/configz 2>/dev/null | jq -c '.kubeletconfig.evictionHard // {}')
    [[ $(jq -r '."memory.available" + " " + ."nodefs.available"' <<<"$e" 2>/dev/null) == "200Mi 10%" ]] && exit 0; sleep 5
done
fail "the running kubelet of cluster2-worker has evictionHard $e"

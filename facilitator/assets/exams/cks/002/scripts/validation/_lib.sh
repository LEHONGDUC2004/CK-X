#!/bin/bash
# Shared helpers for cks-002 checks. Source with: . "$(dirname "$0")/_lib.sh"
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"

ok()   { echo "OK: $*"; exit 0; }
fail() { echo "ERR: $*"; exit 1; }

# Wait until the API server answers /readyz (it restarts after static Pod edits).
wait_api() { local i; for i in $(seq 1 60); do kubectl get --raw /readyz >/dev/null 2>&1 && return 0; sleep 3; done; return 1; }

# True once the Deployment's rollout is complete (retries up to 60s).
rollout_ok() {
    local d=$1 ns=$2 s
    for _ in $(seq 1 20); do
        s=$(kubectl get deploy "$d" -n "$ns" -o jsonpath='{.metadata.generation} {.status.observedGeneration} {.spec.replicas} {.status.updatedReplicas} {.status.availableReplicas} {.status.replicas}' 2>/dev/null)
        set -- $s
        [[ $# -eq 6 && $2 -ge $1 && $3 -eq $4 && $3 -eq $5 && $3 -eq $6 ]] && return 0
        sleep 3
    done
    return 1
}

# Name of one live (not terminating) Pod of the Deployment, selector taken from the Deployment.
live_pod() {
    local sel
    sel=$(kubectl get deploy "$1" -n "$2" -o json 2>/dev/null | jq -r '.spec.selector.matchLabels | to_entries | map("\(.key)=\(.value)") | join(",")') || return 1
    [[ -n $sel ]] || return 1
    kubectl get pods -n "$2" -l "$sel" -o json | jq -r '[.items[] | select(.metadata.deletionTimestamp == null)][0].metadata.name // empty'
}

# jq -e that fails on empty input (a failed kubectl before the pipe gives no JSON at all)
ckx_jq() { local in; in=$(cat); [[ -n $in ]] || in=null; jq "$@" <<<"$in"; }

# probe_in NS LABELS cmd... : run cmd in a throwaway curl pod in NS (labels k=v,k=v); prints its stdout.
# Returns 0 once the pod really ran the command (marker seen), 2 if it never ran (3 tries).
probe_in() {
    local ns=$1 labels=$2 name out i; shift 2
    for i in 1 2 3; do
        name="ckx-probe-$$-$RANDOM"
        # No attach: `kubectl run -i` drops or repeats output on v1.37. Run, wait for completion, read the log.
        kubectl run "$name" -n "$ns" --image=curlimages/curl:8.11.0 --restart=Never --quiet --labels="$labels" \
            --command -- sh -c '"$@"; echo __PROBE_RAN__' sh "$@" >/dev/null 2>&1
        kubectl wait pod "$name" -n "$ns" --for=jsonpath='{.status.phase}'=Succeeded --timeout=90s >/dev/null 2>&1
        out=$(kubectl logs "$name" -n "$ns" 2>/dev/null)
        kubectl delete pod "$name" -n "$ns" --ignore-not-found --wait=false >/dev/null 2>&1
        if [[ $out == *__PROBE_RAN__* ]]; then printf '%s\n' "${out%%__PROBE_RAN__*}"; return 0; fi
        sleep 2
    done
    return 2
}
probe() { kubectl get ns ckx-check >/dev/null 2>&1 || kubectl create ns ckx-check >/dev/null 2>&1; probe_in ckx-check ckx=probe "$@"; }

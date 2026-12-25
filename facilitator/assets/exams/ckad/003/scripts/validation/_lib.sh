#!/bin/bash
# Shared helpers for ckad-003 checks. Source with: . "$(dirname "$0")/_lib.sh"

fail() { echo "$*"; exit 1; }

# Run a command in a throwaway curl pod in namespace ckx-check; prints its stdout.
# Returns 0 once the pod really ran the command (marker seen), 2 if it never ran (3 tries).
probe() {
    local name out i
    kubectl get ns ckx-check >/dev/null 2>&1 || kubectl create ns ckx-check >/dev/null 2>&1
    for i in 1 2 3; do
        name="ckx-probe-$$-$RANDOM"
        # No attach: `kubectl run -i` drops or repeats output on v1.37. Run, wait for completion, read the log.
        kubectl run "$name" -n ckx-check --image=curlimages/curl:8.11.0 --restart=Never --quiet \
            --command -- sh -c '"$@"; echo __PROBE_RAN__' sh "$@" >/dev/null 2>&1
        kubectl wait pod "$name" -n ckx-check --for=jsonpath='{.status.phase}'=Succeeded --timeout=90s >/dev/null 2>&1
        out=$(kubectl logs "$name" -n ckx-check 2>/dev/null)
        kubectl delete pod "$name" -n ckx-check --ignore-not-found --wait=false >/dev/null 2>&1
        if [[ $out == *__PROBE_RAN__* ]]; then printf '%s\n' "${out%%__PROBE_RAN__*}"; return 0; fi
        sleep 2
    done
    return 2
}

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

# Label selector object (stdin) -> string for `kubectl -l`; empty for an empty selector.
selector_str() {
    jq -r '[(.matchLabels // {} | to_entries[] | "\(.key)=\(.value)"),
      (.matchExpressions // [] | .[] | if .operator=="In" then "\(.key) in (\(.values|join(",")))" elif .operator=="NotIn" then "\(.key) notin (\(.values|join(",")))" elif .operator=="Exists" then .key else "!\(.key)" end)] | join(",")'
}

# client gets an answer from the api Pod in backend on 8080.
api_reachable() {
    kubectl wait --for=condition=Ready pod/client -n frontend --timeout=60s >/dev/null 2>&1
    local ip
    ip=$(kubectl get pod api -n backend -o jsonpath='{.status.podIP}')
    kubectl exec client -n frontend -- wget -qO- -T 3 "http://$ip:8080" 2>/dev/null | grep -q api-ok
}

pod_ready() { kubectl wait --for=condition=Ready "pod/$1" -n "$2" --timeout=60s >/dev/null 2>&1; }

# Names of the Deployment's pods that are not being deleted (selector taken from the Deployment).
live_pods() {
    local sel
    sel=$(kubectl get deploy "$1" -n "$2" -o json 2>/dev/null | jq -r '.spec.selector.matchLabels | to_entries | map("\(.key)=\(.value)") | join(",")') || return 1
    [[ -n $sel ]] || return 1
    kubectl get pods -n "$2" -l "$sel" -o json | jq -r '.items[] | select(.metadata.deletionTimestamp == null) | .metadata.name'
}

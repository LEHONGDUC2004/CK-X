#!/bin/bash
. "$(dirname "$0")/_lib.sh"
rollout_ok catalog catalog || fail "Deployment catalog rollout is not complete"
for p in $(live_pods catalog catalog); do
    body=$(kubectl exec "$p" -n catalog -c web -- wget -qO- http://localhost 2>/dev/null)
    [[ $body == "catalog ready" ]] && exit 0
done
fail "nginx in Deployment catalog does not serve 'catalog ready' (got: $(head -c 60 <<<"${body:-nothing}" | tr "\n" " "))"

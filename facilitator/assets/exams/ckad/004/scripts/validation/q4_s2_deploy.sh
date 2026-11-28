#!/bin/bash
. "$(dirname "$0")/_lib.sh"
d=$(kubectl get deploy ledger-api -n fin -o json 2>/dev/null) || fail "Deployment ledger-api not found in namespace fin"
jq -e '.spec.replicas==3' <<<"$d" >/dev/null || fail "Deployment ledger-api has $(jq -r .spec.replicas <<<"$d") replicas (expected 3)"
jq -e '.spec.template.metadata.labels.app=="ledger-api" and .spec.template.metadata.labels.tier=="backend"' <<<"$d" >/dev/null || fail "Pod template lacks labels app=ledger-api, tier=backend"
jq -e 'any(.spec.template.spec.containers[]; .name=="api" and .image=="nginx:1.25-alpine"
        and any(.ports[]?; .containerPort==80)
        and any(.env[]?; .name=="LEDGER_MODE" and .value=="strict")
        and any(.env[]?; .name=="LEDGER_REGION" and .value=="eu-west"))' <<<"$d" >/dev/null \
    || fail "container api does not match the Pod (image, port 80, LEDGER_MODE, LEDGER_REGION)"
rollout_ok ledger-api fin || fail "Deployment ledger-api is not fully rolled out"

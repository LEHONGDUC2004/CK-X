#!/bin/bash
. "$(dirname "$0")/_lib.sh"
p=$(kubectl get deploy gateway -n gw -o json 2>/dev/null | jq -c '.spec.template.spec.containers[0].readinessProbe.httpGet // empty') || fail "Deployment gateway not found in namespace gw"
jq -e '.path=="/ready" and (.port==8080 or .port=="8080") and any(.httpHeaders[]?; (.name|ascii_downcase)=="x-probe" and .value=="k8s")' <<<"${p:-null}" >/dev/null || fail "Readiness probe is not GET /ready:8080 with header X-Probe: k8s ($p)"

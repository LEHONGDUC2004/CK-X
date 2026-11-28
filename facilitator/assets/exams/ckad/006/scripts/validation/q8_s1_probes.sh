#!/bin/bash
. "$(dirname "$0")/_lib.sh"
d=$(kubectl get deploy api -n probes6 -o json 2>/dev/null) || fail "Deployment api not found in namespace probes6"
c=$(jq -c '.spec.template.spec.containers[] | select(.name=="api")' <<<"$d")
jq -e '.startupProbe | (.tcpSocket.port|tostring|IN("http","8080")) and .periodSeconds==2 and ((.failureThreshold // 3) * 2 >= 60) and ((.failureThreshold // 3) * 2 <= 62)' <<<"$c" >/dev/null || fail "startup probe is $(jq -c .startupProbe <<<"$c")"
jq -e '.livenessProbe | .httpGet.path=="/healthz" and (.httpGet.port|tostring|IN("http","8080")) and (.periodSeconds // 10)==10' <<<"$c" >/dev/null || fail "liveness probe is $(jq -c .livenessProbe <<<"$c")"
jq -e '.readinessProbe.exec.command | join(" ") | test("test -f /tmp/ready")' <<<"$c" >/dev/null || fail "readiness probe does not run test -f /tmp/ready: $(jq -c .readinessProbe <<<"$c")"

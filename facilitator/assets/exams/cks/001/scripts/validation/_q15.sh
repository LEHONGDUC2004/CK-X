#!/bin/bash
# q15 helpers: server-side dry-run of a Pod (optionally with an initContainer) in a namespace.
. "$(dirname "$0")/_lib.sh"
wait_api || fail "API not ready"

# dry NS IMAGE [INITIMAGE] -> prints output; returns kubectl's exit code
dry() {
  local ns=$1 img=$2 init=${3:-} initblock=""
  [[ -n $init ]] && initblock="  initContainers: [{name: i, image: '$init', command: ['true']}]"
  kubectl create --dry-run=server -f - 2>&1 <<YAML
apiVersion: v1
kind: Pod
metadata: {name: ckx-vap-test, namespace: $ns}
spec:
$initblock
  containers: [{name: c, image: '$img'}]
YAML
}
# want_allowed / want_denied: retry up to 30s (policy compilation takes a moment)
want_allowed() { local o i; for i in 1 2 3 4 5 6 7 8 9 10; do o=$(dry "$@") && return 0; sleep 3; done; echo "expected ALLOWED $*: $o"; return 1; }
want_denied() { local o i; for i in 1 2 3 4 5 6 7 8 9 10; do o=$(dry "$@") || { [[ $o == *ValidatingAdmissionPolicy* ]] && return 0; }; sleep 3; done; echo "expected DENIED by a ValidatingAdmissionPolicy $*: $o"; return 1; }

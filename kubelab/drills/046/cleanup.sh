#!/usr/bin/env bash
set -euo pipefail
[[ $(kubectl config current-context) == cka-drills ]] || { echo 'Cần context cka-drills'; exit 1; }
k(){ kubectl -n cka-drills "$@"; }
k delete deployment/web configmap/settings --ignore-not-found --timeout=60s

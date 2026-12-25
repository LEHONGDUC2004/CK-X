#!/bin/bash
. "$(dirname "$0")/_q15.sh"
r=$(want_denied payments quay.io/prometheus/busybox:latest) || fail "policy does not deny in the labeled namespace: $r"
r=$(want_allowed scratch quay.io/prometheus/busybox:latest) || fail "unlabeled namespace scratch is restricted too: $r"
r=$(want_allowed scratch registry.k8s.io/pause:3.10 quay.io/prometheus/busybox:latest) || fail "$r"
exit 0

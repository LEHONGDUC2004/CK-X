#!/bin/bash
. "$(dirname "$0")/_q15.sh"
r=$(want_denied payments registry.k8s.io/pause:3.10 quay.io/prometheus/busybox:latest) || fail "initContainer not checked: $r"
r=$(want_denied payments docker.io/library/busybox:1.37 docker.io/evil/busybox:1.37) || fail "initContainer not checked: $r"
r=$(want_allowed payments registry.k8s.io/pause:3.10 docker.io/library/busybox:1.37) || fail "$r"
exit 0

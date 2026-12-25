#!/bin/bash
. "$(dirname "$0")/_q15.sh"
for img in registry.k8s.io/pause:3.10 docker.io/library/busybox:1.37; do r=$(want_allowed payments "$img") || fail "$r"; done
for img in quay.io/prometheus/busybox:latest docker.io/evil/busybox:1.37 registry.k8s.io.evil.com/pause:3.10 busybox:1.37; do
  r=$(want_denied payments "$img") || fail "$r"
done
exit 0

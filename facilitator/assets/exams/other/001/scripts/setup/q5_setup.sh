#!/bin/bash
# Setup script for Question 5: Docker daemon configuration

# Keep a copy of the current daemon configuration
mkdir -p /etc/docker
[ -f /etc/docker/daemon.json ] || echo "{}" > /etc/docker/daemon.json
cp /etc/docker/daemon.json /etc/docker/daemon.json.backup

echo "Setup for Question 5 complete."
exit 0

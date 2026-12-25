#!/bin/bash
# Setup script for Question 7: Docker networking

# Remove any existing containers, then the network they use
docker rm -f app1 app2 &> /dev/null
docker network rm app-network &> /dev/null

# Ensure alpine image is available
docker pull alpine:latest &> /dev/null

echo "Setup for Question 7 complete."
exit 0 
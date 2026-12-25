#!/bin/bash
# Setup script for Question 3: Docker volumes

# Remove any existing container, then its volume
docker rm -f volume-test &> /dev/null
docker volume rm data-volume &> /dev/null

# Pull the alpine image
docker pull alpine:latest &> /dev/null

echo "Setup for Question 3 complete."
exit 0 
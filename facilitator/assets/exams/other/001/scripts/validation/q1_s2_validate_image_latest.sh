#!/bin/bash
# Validate script for Question 1, Step 2: Check if docker-speedrun:latest image exists

# Check if the image exists
latest=$(docker image inspect -f '{{.Id}}' docker-speedrun:latest 2>/dev/null)

if [ -n "$latest" ] && [ "$latest" == "$(docker image inspect -f '{{.Id}}' docker-speedrun:v1 2>/dev/null)" ]; then
  echo "✅ Image 'docker-speedrun:latest' is the same image as v1"
  exit 0
else
  echo "❌ Image 'docker-speedrun:latest' does not exist or is not the same image as docker-speedrun:v1"
  exit 1
fi
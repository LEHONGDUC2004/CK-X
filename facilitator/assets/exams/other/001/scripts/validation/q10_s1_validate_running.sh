#!/bin/bash
# Validate script for Question 10, Step 1: Check if limited-resources container is running

# Check if the container exists and is running
docker inspect --format='{{.State.Running}}' limited-resources &> /dev/null

if [ $? -eq 0 ]; then
  running=$(docker inspect --format='{{.State.Running}}' limited-resources)
  image=$(docker inspect --format='{{.Config.Image}}' limited-resources)
  args=$(docker inspect --format='{{join .Config.Entrypoint " "}} {{join .Config.Cmd " "}}' limited-resources)
  if [ "$running" != "true" ]; then
    echo "❌ Container 'limited-resources' exists but is not running"
    exit 1
  elif [[ "$image" == *stress* ]] && grep -Eq '(^| )(--cpu[= ]|-c ?)1( |$)' <<< "$args"; then
    echo "✅ Container 'limited-resources' is running a CPU stress test"
    exit 0
  else
    echo "❌ Container 'limited-resources' must run the stress image with a test on 1 CPU (image: $image, command: $args)"
    exit 1
  fi
else
  echo "❌ Container 'limited-resources' does not exist"
  exit 1
fi 
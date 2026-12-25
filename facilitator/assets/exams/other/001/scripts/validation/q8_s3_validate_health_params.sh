#!/bin/bash
# Validate script for Question 8, Step 3: Check if health check parameters are correct

# Check if the container exists
docker inspect healthy-app &> /dev/null

if [ $? -ne 0 ]; then
  echo "❌ Container 'healthy-app' does not exist"
  exit 1
fi

# Get health check parameters
health_check=$(docker inspect --format='{{json .Config.Healthcheck}}' healthy-app)

# Each parameter on its own field (durations are in nanoseconds)
if ! jq -e '.Interval == 30000000000 and .Timeout == 10000000000 and .StartPeriod == 5000000000 and .Retries == 3' <<< "${health_check:-null}" > /dev/null; then
  echo "❌ Expected interval 30s, timeout 10s, start period 5s, retries 3; found: $health_check"
  exit 1
fi

# If we got here, all checks passed
echo "✅ All health check parameters are set correctly"
exit 0 
#!/bin/bash
# Validate script for Question 14, Step 2: secure-app runs app.py from /app as appuser

# Check if the container exists and is running
docker inspect secure-app &> /dev/null

if [ $? -ne 0 ]; then
  echo "❌ Container 'secure-app' does not exist"
  exit 1
fi

user_id=$(docker inspect --format='{{.Config.User}}' secure-app)
if [[ ! "$user_id" =~ ^(appuser|1001)(:.*)?$ ]]; then
  echo "❌ Container does not run as appuser / UID 1001 (user: '$user_id')"
  exit 1
fi

workdir=$(docker inspect --format='{{.Config.WorkingDir}}' secure-app)
command=$(docker inspect --format='{{.Path}} {{join .Args " "}}' secure-app)
if [[ "${workdir%/}" != "/app" || "$command" != *app.py* ]]; then
  echo "❌ Container does not run app.py in /app (workdir: $workdir, command: $command)"
  exit 1
fi

# The app exits after 30s and its output may be buffered until then, so logs are only checked once it has exited
state=$(docker inspect --format='{{.State.Status}} {{.State.ExitCode}}' secure-app)
if [[ "$state" == running* ]] || { [[ "$state" == "exited 0" ]] && docker logs secure-app 2>&1 | grep -q "Starting secure application"; }; then
  echo "✅ Container runs the application as appuser"
  exit 0
fi

echo "❌ The application in 'secure-app' did not run successfully (status and exit code: $state)"
exit 1

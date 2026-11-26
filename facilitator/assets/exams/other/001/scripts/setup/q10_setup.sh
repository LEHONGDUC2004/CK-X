#!/bin/bash
# Setup script for Question 10: Container resource limits

# Remove any existing container with the same name
docker rm -f limited-resources &> /dev/null

# Provide the `stress` image the task uses (there is no official `stress` image on Docker Hub):
# progrium/stress (its entrypoint is stress), or a local stress-ng build where it cannot be
# pulled (it has no arm64 variant)
if docker pull progrium/stress:latest &> /dev/null; then
    docker tag progrium/stress:latest stress:latest
else
    mkdir -p /tmp/exam/q10
    cat > /tmp/exam/q10/Dockerfile << EOF
FROM alpine:latest
RUN apk add --no-cache stress-ng
ENTRYPOINT ["stress-ng"]
EOF
    docker build -t stress:latest /tmp/exam/q10
fi

echo "Setup for Question 10 complete."
exit 0 
#!/bin/bash
# Setup script for Question 16: local registry and digests

mkdir -p /tmp/exam/q16

# A fresh, empty local registry
docker rm -fv registry &> /dev/null
docker run -d -p 5000:5000 --restart=always --name registry registry:2

# Create a simple app
mkdir -p /tmp/exam/q16/secure-app
cat > /tmp/exam/q16/secure-app/Dockerfile << EOF
FROM alpine:latest
CMD ["echo", "This is the secure app"]
EOF

# Remove leftovers of earlier attempts
docker rm -f digest-app &> /dev/null
docker images --format '{{.Repository}}:{{.Tag}}' | grep '^localhost:5000/secure-app:' | xargs -r docker rmi -f &> /dev/null
rm -f /tmp/exam/q16/digest.txt

echo "Setup for Question 16 complete."
exit 0

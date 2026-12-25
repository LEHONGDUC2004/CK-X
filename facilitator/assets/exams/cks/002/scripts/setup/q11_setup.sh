#!/bin/bash
# Q11: Dockerfile with USER root, manifest with privileged: true (rewritten on every run)
mkdir -p /opt/course/11/subtle-bee
cat > /opt/course/11/subtle-bee/Dockerfile <<'EOF'
FROM ubuntu:24.04
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates curl && rm -rf /var/lib/apt/lists/*
COPY app /usr/local/bin/app
USER root
ENTRYPOINT ["/usr/local/bin/app"]
EOF
cat > /opt/course/11/subtle-bee/deployment.yaml <<'EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: subtle-bee
  namespace: default
spec:
  replicas: 1
  selector:
    matchLabels:
      app: subtle-bee
  template:
    metadata:
      labels:
        app: subtle-bee
    spec:
      containers:
      - name: app
        image: subtle-bee:1.0
        securityContext:
          runAsUser: 65534
          readOnlyRootFilesystem: true
          privileged: true
        ports:
        - containerPort: 8080
EOF
chown -R candidate: /opt/course/11 2>/dev/null || true
exit 0

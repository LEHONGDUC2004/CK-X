#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
retry(){ for i in 1 2 3 4 5; do "$@" && return 0; sleep 5; done; return 1; }
wait_api(){ for i in $(seq 1 80); do kubectl get --raw /readyz >/dev/null 2>&1 && return 0; sleep 3; done; return 1; }
mkdir -p /home/candidate/subtle-bee
cat > /home/candidate/subtle-bee/Dockerfile <<'EOF'
FROM ubuntu:24.04
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates curl && rm -rf /var/lib/apt/lists/*
COPY app /usr/local/bin/app
USER root
ENTRYPOINT ["/usr/local/bin/app"]
EOF
cat > /home/candidate/subtle-bee/deployment.yaml <<'EOF'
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
chown -R candidate: /home/candidate/subtle-bee 2>/dev/null || true
exit 0

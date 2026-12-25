#!/bin/bash
. "$(dirname "$0")/_lib.sh"
d=/opt/course/11/subtle-bee
t=$(mktemp -d)
cat > $t/Dockerfile <<'EOF'
FROM ubuntu:24.04
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates curl && rm -rf /var/lib/apt/lists/*
COPY app /usr/local/bin/app
USER root
ENTRYPOINT ["/usr/local/bin/app"]
EOF
cat > $t/deployment.yaml <<'EOF'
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
for f in Dockerfile deployment.yaml; do
  [ -f $d/$f ] || fail "$f missing"
  [ "$(wc -l < $d/$f | tr -d ' ')" = "$(wc -l < $t/$f | tr -d ' ')" ] || fail "$f: lines were added or removed"
  n=$(diff $t/$f $d/$f | grep -c '^>')
  [ "$n" = "1" ] || fail "$f: $n lines changed, expected exactly 1"
done
ok "exactly one line changed in each file"

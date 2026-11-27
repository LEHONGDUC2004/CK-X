#!/bin/bash
# Q11: Ingress and PodDisruptionBudget manifests written for removed beta APIs.
kubectl delete namespace legacy-apps --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace legacy-apps >/dev/null
kubectl -n legacy-apps create deployment legacy --image=nginx:1.25-alpine --replicas=2 >/dev/null
kubectl -n legacy-apps expose deployment legacy --port=80 >/dev/null
rm -rf /opt/course/11 && mkdir -p /opt/course/11
cat > /opt/course/11/ingress.yaml <<'YAML'
apiVersion: networking.k8s.io/v1beta1
kind: Ingress
metadata:
  name: legacy
  namespace: legacy-apps
spec:
  ingressClassName: traefik
  rules:
  - host: legacy.local
    http:
      paths:
      - path: /
        backend:
          serviceName: legacy
          servicePort: 80
YAML
cat > /opt/course/11/pdb.yaml <<'YAML'
apiVersion: policy/v1beta1
kind: PodDisruptionBudget
metadata:
  name: legacy-pdb
  namespace: legacy-apps
spec:
  minAvailable: 1
  selector:
    matchLabels:
      app: legacy
YAML
exit 0

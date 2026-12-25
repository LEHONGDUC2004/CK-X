#!/bin/bash
# Q15: the tenant operator as a Kustomize base. A small shell loop plays the operator: it creates ConfigMap tenant-<name> for every Tenant.
kubectl delete clusterrolebinding tenant-operator --ignore-not-found >/dev/null 2>&1
kubectl delete clusterrole tenant-operator --ignore-not-found >/dev/null 2>&1
kubectl delete crd tenants.ops.example.com --ignore-not-found --wait=true >/dev/null 2>&1
for n in tenants15 operators; do kubectl delete namespace $n --ignore-not-found --wait=true >/dev/null 2>&1; done
kubectl create namespace tenants15 >/dev/null
B=/opt/course/15/operator
rm -rf /opt/course/15 && mkdir -p $B
cat > $B/kustomization.yaml <<'YAML'
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization
resources: [crd.yaml, rbac.yaml, deployment.yaml]
YAML
cat > $B/crd.yaml <<'YAML'
apiVersion: apiextensions.k8s.io/v1
kind: CustomResourceDefinition
metadata: {name: tenants.ops.example.com}
spec:
  group: ops.example.com
  scope: Namespaced
  names: {plural: tenants, singular: tenant, kind: Tenant}
  versions:
  - name: v1
    served: true
    storage: true
    schema:
      openAPIV3Schema:
        type: object
        required: [spec]
        properties:
          spec:
            type: object
            required: [seats]
            properties:
              seats: {type: integer, minimum: 1, description: Number of users the tenant may have}
YAML
cat > $B/rbac.yaml <<'YAML'
apiVersion: v1
kind: ServiceAccount
metadata: {name: tenant-operator, namespace: operators}
---
apiVersion: rbac.authorization.k8s.io/v1
kind: ClusterRole
metadata: {name: tenant-operator}
rules:
- {apiGroups: [ops.example.com], resources: [tenants], verbs: [get, list, watch]}
- {apiGroups: [""], resources: [configmaps], verbs: [get, create]}
---
apiVersion: rbac.authorization.k8s.io/v1
kind: ClusterRoleBinding
metadata: {name: tenant-operator}
roleRef: {apiGroup: rbac.authorization.k8s.io, kind: ClusterRole, name: tenant-operator}
subjects:
- {kind: ServiceAccount, name: tenant-operator, namespace: operators}
YAML
cat > $B/deployment.yaml <<'YAML'
apiVersion: apps/v1
kind: Deployment
metadata: {name: tenant-operator, namespace: operators}
spec:
  replicas: 1
  selector: {matchLabels: {app: tenant-operator}}
  template:
    metadata: {labels: {app: tenant-operator}}
    spec:
      serviceAccountName: tenant-operator
      terminationGracePeriodSeconds: 2
      containers:
      - name: operator
        image: curlimages/curl:8.11.0
        env: [{name: WATCH_NAMESPACE, value: operators}]
        command: ["sh", "-c"]
        args:
        - |
          S=/var/run/secrets/kubernetes.io/serviceaccount; A=https://$KUBERNETES_SERVICE_HOST:$KUBERNETES_SERVICE_PORT
          api() { curl -s --cacert $S/ca.crt -H "Authorization: Bearer $(cat $S/token)" "$@"; }
          echo "watching tenants in namespace $WATCH_NAMESPACE"
          while true; do
            for t in $(api "$A/apis/ops.example.com/v1/namespaces/$WATCH_NAMESPACE/tenants?pretty=false" | grep -o '"name":"[a-z0-9-]*","namespace"' | cut -d'"' -f4); do
              api -o /dev/null -X POST -H 'Content-Type: application/json' "$A/api/v1/namespaces/$WATCH_NAMESPACE/configmaps" -d "{\"metadata\":{\"name\":\"tenant-$t\"},\"data\":{\"managed-by\":\"tenant-operator\"}}"
            done
            sleep 3
          done
YAML
find $B -type f -exec md5sum {} + | sort -k2 > /opt/course/15/.base.md5
exit 0

#!/bin/bash
# Q16: CRD databases.stable.example.com with three objects in two namespaces.
kubectl delete namespace dbs-a dbs-b --ignore-not-found --wait=true >/dev/null 2>&1
kubectl delete crd databases.stable.example.com --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace dbs-a >/dev/null; kubectl create namespace dbs-b >/dev/null
rm -rf /opt/course/16 && mkdir -p /opt/course/16
kubectl apply -f - >/dev/null <<'YAML'
apiVersion: apiextensions.k8s.io/v1
kind: CustomResourceDefinition
metadata: {name: databases.stable.example.com}
spec:
  group: stable.example.com
  scope: Namespaced
  names: {plural: databases, singular: database, kind: Database, shortNames: [sdb]}
  versions:
  - name: v1
    served: true
    storage: true
    schema:
      openAPIV3Schema:
        type: object
        properties:
          spec:
            type: object
            properties:
              engine: {type: string}
              size: {type: integer}
YAML
kubectl wait --for=condition=Established crd/databases.stable.example.com --timeout=60s >/dev/null 2>&1
for o in dbs-a:orders-db:10 dbs-b:users-db:5 dbs-b:tmp-db:1; do IFS=: read -r ns n sz <<<"$o"
kubectl apply -f - >/dev/null <<YAML
apiVersion: stable.example.com/v1
kind: Database
metadata: {name: $n, namespace: $ns}
spec: {engine: postgres, size: $sz}
YAML
done
exit 0

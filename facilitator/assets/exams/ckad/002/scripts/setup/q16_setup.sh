#!/bin/bash
# Q16: CRD backups.stable.example.com is installed; candidate creates a custom resource.
kubectl delete namespace ops --ignore-not-found --wait=true >/dev/null 2>&1
kubectl delete crd backups.stable.example.com --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace ops >/dev/null
rm -rf /opt/course/16 && mkdir -p /opt/course/16
kubectl apply -f - >/dev/null <<'YAML'
apiVersion: apiextensions.k8s.io/v1
kind: CustomResourceDefinition
metadata:
  name: backups.stable.example.com
spec:
  group: stable.example.com
  scope: Namespaced
  names:
    plural: backups
    singular: backup
    kind: Backup
    shortNames: [bkp]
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
            required: [schedule, target]
            properties:
              schedule:
                type: string
              retentionDays:
                type: integer
                minimum: 1
              target:
                type: string
YAML
kubectl wait --for=condition=Established crd/backups.stable.example.com --timeout=60s >/dev/null 2>&1
exit 0

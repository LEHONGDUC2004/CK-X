#!/bin/bash
kubectl delete crd widgets.app.example.com --ignore-not-found --wait=true >/dev/null 2>&1
kubectl delete namespace crd6 --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace crd6 >/dev/null
kubectl apply -f - >/dev/null <<'YAML'
apiVersion: apiextensions.k8s.io/v1
kind: CustomResourceDefinition
metadata: {name: widgets.app.example.com}
spec:
  group: app.example.com
  scope: Namespaced
  names: {kind: Widget, plural: widgets, singular: widget}
  versions:
  - name: v1
    served: true
    storage: true
    schema:
      openAPIV3Schema:
        type: object
        properties:
          spec: {type: object, properties: {size: {type: integer}}}
YAML
kubectl wait --for=condition=Established crd/widgets.app.example.com --timeout=30s >/dev/null
printf 'apiVersion: app.example.com/v1\nkind: Widget\nmetadata: {name: w1, namespace: crd6}\nspec: {size: 1}\n' | kubectl apply -f - >/dev/null
exit 0

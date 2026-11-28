#!/bin/bash
# Q15: CRD widgets.shop.example.com with a strict schema.
kubectl delete crd widgets.shop.example.com --ignore-not-found --wait=true >/dev/null 2>&1
kubectl delete namespace widgets --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace widgets >/dev/null
rm -rf /opt/course/15 && mkdir -p /opt/course/15
kubectl apply -f - >/dev/null <<'YAML'
apiVersion: apiextensions.k8s.io/v1
kind: CustomResourceDefinition
metadata: {name: widgets.shop.example.com}
spec:
  group: shop.example.com
  scope: Namespaced
  names: {plural: widgets, singular: widget, kind: Widget, shortNames: [wdg, wid]}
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
            required: [color, sizeInches, ownerTeam]
            properties:
              color: {type: string, enum: [blue, green, red], description: Colour of the widget}
              sizeInches: {type: integer, minimum: 1, maximum: 10, description: Size of the widget in inches}
              ownerTeam: {type: string, description: Name of the team that owns the widget}
YAML
kubectl wait --for=condition=Established crd/widgets.shop.example.com --timeout=60s >/dev/null 2>&1
exit 0

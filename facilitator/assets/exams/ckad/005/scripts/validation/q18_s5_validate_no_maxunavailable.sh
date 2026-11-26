#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
v=$(kubectl get pdb critical-pdb -n jungle -o jsonpath='{.spec.maxUnavailable}' 2>/dev/null)
if kubectl get pdb critical-pdb -n jungle >/dev/null 2>&1 && [ -z "$v" ]; then echo "Success: maxUnavailable not set"; exit 0; else echo "Error: PDB critical-pdb is missing or sets maxUnavailable='$v'"; exit 1; fi

#!/bin/bash
# Validate script for Question 12, Step 2: Check if release issue is fixed

# Check if helm command is available
if ! command -v helm &> /dev/null; then
  echo "❌ Helm command not found in PATH"
  exit 1
fi

# Check if the release exists
release_info=$(helm list -n default -f "buggy-app" 2>&1)

if [ $? -ne 0 ] || ! echo "$release_info" | grep -q "buggy-app"; then
  echo "❌ Release 'buggy-app' not found in namespace 'default'"
  echo "Current releases:"
  helm list -n default
  exit 1
fi

# Check if the release status is deployed/succeeded
status=$(helm list -n default -f "buggy-app" -o json | jq -r '.[0].status')
if [ "$status" != "deployed" ]; then
  echo "❌ Release 'buggy-app' is not in 'deployed' status (current: $status)"
  exit 1
fi

# Check if the pods are running
deploy_name=$(kubectl get deployments -n default -o custom-columns=NAME:.metadata.name | grep "buggy-app" | head -1)
if [ -z "$deploy_name" ]; then
  echo "❌ Could not find any deployment for 'buggy-app'"
  echo "Available deployments:"
  kubectl get deployments -n default
  exit 1
fi

# The fix must be in the release itself, not only patched into the Deployment
manifest=$(helm get manifest buggy-app -n default)
if [ -z "$manifest" ] || grep -q "nonexistenttag" <<< "$manifest"; then
  echo "❌ The release 'buggy-app' still uses the broken image tag"
  exit 1
fi

# The rollout must finish and the pods must still be ready a moment later (not crash looping)
if ! kubectl rollout status deployment/"$deploy_name" -n default --timeout=60s; then
  echo "❌ Deployment '$deploy_name' is not available"
  kubectl get pods -n default -l app.kubernetes.io/instance=buggy-app -o wide
  exit 1
fi
sleep 5
if ! kubectl get pods -n default -l app.kubernetes.io/instance=buggy-app -o json |
     jq -e '[.items[] | select(.metadata.deletionTimestamp == null)] | length > 0 and all(.[]; any(.status.conditions[]?; .type == "Ready" and .status == "True"))' > /dev/null; then
  echo "❌ Pods of 'buggy-app' are not ready"
  kubectl get pods -n default -l app.kubernetes.io/instance=buggy-app -o wide
  exit 1
fi

echo "✅ 'buggy-app' release has been fixed and is running correctly"
echo "Release status: $status"
exit 0
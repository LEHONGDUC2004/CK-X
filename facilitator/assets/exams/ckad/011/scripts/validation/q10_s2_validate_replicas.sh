#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
# Question 12 upgrades this release to 3 replicas, so check the values it was installed with (revision 1)
v=$(helm get values my-release -n tide --revision 1 -o json 2>/dev/null | jq -r '.replicaCount // empty')
if [ "$v" = "2" ]; then
  echo "Success: my-release was installed with replicaCount=2"
  exit 0
fi
echo "Error: my-release revision 1 has replicaCount '$v', expected 2 (helm install ... --set replicaCount=2)"
exit 1

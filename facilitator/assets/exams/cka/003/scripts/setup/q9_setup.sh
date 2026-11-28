#!/bin/bash
# Q9: ServiceAccount and RBAC for a second scheduler; its configuration file.
kubectl -n kube-system delete deployment my-scheduler --ignore-not-found >/dev/null 2>&1
kubectl -n kube-system delete configmap my-scheduler-config --ignore-not-found >/dev/null 2>&1
kubectl delete namespace sched9 --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace sched9 >/dev/null
kubectl -n kube-system create serviceaccount my-scheduler --dry-run=client -o yaml | kubectl apply -f - >/dev/null
kubectl create clusterrolebinding my-scheduler-kube-scheduler --clusterrole=system:kube-scheduler --serviceaccount=kube-system:my-scheduler --dry-run=client -o yaml | kubectl apply -f - >/dev/null
kubectl create clusterrolebinding my-scheduler-volume-scheduler --clusterrole=system:volume-scheduler --serviceaccount=kube-system:my-scheduler --dry-run=client -o yaml | kubectl apply -f - >/dev/null
kubectl -n kube-system create rolebinding my-scheduler-auth-reader --role=extension-apiserver-authentication-reader --serviceaccount=kube-system:my-scheduler --dry-run=client -o yaml | kubectl apply -f - >/dev/null
rm -rf /opt/course/9 && mkdir -p /opt/course/9
cat > /opt/course/9/my-scheduler-config.yaml <<'YAML'
apiVersion: kubescheduler.config.k8s.io/v1
kind: KubeSchedulerConfiguration
profiles:
- schedulerName: my-scheduler
leaderElection:
  leaderElect: false
YAML
exit 0

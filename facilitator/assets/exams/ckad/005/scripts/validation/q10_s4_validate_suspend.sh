#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
# The CronJob starts unsuspended, so it only counts as resumed once the other changes were made
IFS='|' read -r s d c <<<"$(kubectl get cronjob data-sync -n prowl -o jsonpath='{.spec.suspend}|{.spec.startingDeadlineSeconds}|{.spec.concurrencyPolicy}' 2>/dev/null)"
if [ "$s" != "true" ] && [ "$d" = "200" ] && [ "$c" = "Forbid" ]; then echo "Success: cronjob resumed after the changes"; exit 0; else echo "Error: suspend='$s' startingDeadlineSeconds='$d' concurrencyPolicy='$c', expected a resumed CronJob with the new settings"; exit 1; fi

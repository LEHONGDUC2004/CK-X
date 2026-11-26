#!/bin/bash
# ===============================================================================
#  collect-exam-report <report-dir> [exam-id]
#
#  Saves what this exam server holds before a session's cleanup destroys it, so
#  the session can still be studied afterwards. The facilitator runs it on every
#  exam server of the session when the session is terminated, right before the
#  clusters are deleted and the servers are reset. <report-dir> is a folder under
#  /exam-reports, which is the host folder ./exam-reports of the repository.
#
#    clusters/<cluster>/  this server's cluster: every object as YAML (one file
#                         per namespace, plus cluster-scoped.yaml), events,
#                         describe output, pod logs, Helm releases
#    servers/<host>/      what the candidate did on this server: shell history
#                         (commands.txt has the time of every command), the files
#                         under /home/candidate, /root, /tmp/exam and /opt, local Docker
#                         images and containers
#
#  With an exam id it also saves the exam itself from the facilitator: REPORT.md,
#  the grading with what every check printed, questions and reference answers.
#  A report is never overwritten: a server or cluster already in it is skipped,
#  and so is any exam file already there.
#  Best effort: a failed step is noted in collect.log and never stops the rest.
# ===============================================================================
REPORT=${1:?usage: collect-exam-report <report-dir> [exam-id]}
EXAM_ID=${2:-}
[[ $EXAM_ID =~ ^[A-Za-z0-9-]*$ ]] || EXAM_ID=""
HOST=$(hostname)
H=/home/candidate
S="$REPORT/servers/$HOST"
LOG="$S/collect.log"
mkdir -p "$REPORT/servers" || exit 1
# Once saved, a server stays as saved: after a reset its files are no longer the session's
if ! mkdir "$S" 2>/dev/null; then
  echo "collect-exam-report: $REPORT already has $HOST, left unchanged"
  exit 0
fi
case "$REPORT" in /exam-reports/*)
  mountpoint -q /exam-reports || echo "WARNING: /exam-reports is not mounted from the host, so this report is lost when the server is reset" >> "$LOG" ;;
esac

# run <file> <command...>: the command's output goes to <file>, a failure is noted in collect.log
run() {
  local out=$1; shift
  "$@" > "$out" 2>> "$LOG" || echo "failed (exit $?): $*" >> "$LOG"
}
k() { kubectl --request-timeout=20s "$@"; }

# ---- What the candidate did on this server -----------------------------------
if [ -s "$H/.bash_history" ]; then
  cp "$H/.bash_history" "$S/bash_history"
  # The jumphost image stores the time of every command as a "#<epoch>" line
  if grep -qE '^#[0-9]{9,11}$' "$H/.bash_history"; then
    ts=""
    {
      echo "# time (UTC)        command"
      while IFS= read -r line; do
        if [[ $line =~ ^#([0-9]{9,11})$ ]]; then
          printf -v ts '%(%F %T)T' "${BASH_REMATCH[1]}"
        else
          printf '%s  %s\n' "${ts:-unknown time}" "$line"
        fi
      done < "$H/.bash_history"
    } > "$S/commands.txt"
  fi
fi

# Files the candidate created or edited: files.txt lists them all (oldest change
# first), files/ holds a copy of each one under 1 MB.
FILE_ROOTS=(home/candidate root tmp/exam opt)
PRUNE=( -path home/candidate/.kube -o -path home/candidate/.cache -o -path home/candidate/.minikube -o -path home/candidate/.docker )
( cd / && find "${FILE_ROOTS[@]}" -xdev \( "${PRUNE[@]}" \) -prune -o -type f -printf '%TY-%Tm-%Td %TH:%TM  %8s  /%p\n' 2>/dev/null ) | sort > "$S/files.txt"
mkdir -p "$S/files"
( cd / && find "${FILE_ROOTS[@]}" -xdev \( "${PRUNE[@]}" \) -prune -o -type f -size -1024k -print0 2>/dev/null ) |
  tar -C / --null -T - -cf - 2>> "$LOG" | tar -xf - -C "$S/files" 2>> "$LOG"

run "$S/docker.txt" bash -c 'docker ps -a && echo && docker images'

# ---- This server's cluster --------------------------------------------------------
# Multi-server exams bind one cluster to each server (marker written by the
# facilitator); single-server exams use the shared kubeconfig.
cluster=$(cat "$H/.exam-cluster" 2>/dev/null)
if [ -n "$cluster" ] && [ -f "$H/.kube/kubeconfig-$cluster" ]; then
  export KUBECONFIG="$H/.kube/kubeconfig-$cluster"
else
  cluster=default
  export KUBECONFIG="$H/.kube/kubeconfig"
fi
C="$REPORT/clusters/$cluster"
mkdir -p "$REPORT/clusters"
if ! mkdir "$C" 2>/dev/null; then
  echo "cluster $cluster: already saved by another server" >> "$LOG"
elif ! k get --raw=/readyz > /dev/null 2>> "$LOG"; then
  echo "cluster $cluster: API server not reachable, cluster not saved" | tee "$C/NOT-SAVED.txt" >> "$LOG"
else
  mkdir -p "$C/namespaces" "$C/logs"
  run "$C/kubeconfig-view.txt" k config view
  run "$C/nodes.txt" k get nodes -o wide --show-labels
  run "$C/overview.txt" k get all,cm,secret,sa,role,rolebinding,netpol,pvc,ing,quota,limitrange,pdb -A -o wide
  k get ns,pv,sc,clusterrole,clusterrolebinding,crd,priorityclass -o wide >> "$C/overview.txt" 2>> "$LOG"
  run "$C/events.txt" k get events -A --sort-by=.lastTimestamp -o wide
  run "$C/describe-pods.txt" k describe pods -A
  run "$C/describe-nodes.txt" k describe nodes
  run "$C/helm-releases.txt" helm list -A

  # Every object in full YAML: one file per namespace plus the cluster-scoped ones
  # (CRD schemas and metrics are left out: large and never the candidate's work)
  skip='events|events\.events\.k8s\.io|componentstatuses|customresourcedefinitions\.apiextensions\.k8s\.io|.*\.metrics\.k8s\.io'
  types() { k api-resources --verbs=list "$@" -o name 2>> "$LOG" | grep -vxE "$skip" | paste -sd, -; }
  run "$C/cluster-scoped.yaml" k get "$(types --namespaced=false)" -o yaml
  ns_types=$(types --namespaced=true)
  for ns in $(k get ns -o jsonpath='{.items[*].metadata.name}' 2>> "$LOG"); do
    run "$C/namespaces/$ns.yaml" k get "$ns_types" -n "$ns" -o yaml
  done

  # Pod logs: the last 300 lines of every container, plus the previous run of restarted ones
  k get pods -A -o jsonpath='{range .items[*]}{.metadata.namespace} {.metadata.name} {.status.containerStatuses[*].restartCount}{"\n"}{end}' 2>> "$LOG" |
  while read -r ns pod restarts; do
    f="$C/logs/${ns}_${pod}.log"
    k logs -n "$ns" "$pod" --all-containers --prefix --timestamps --tail=300 > "$f" 2>&1 < /dev/null
    if [ -n "$(tr -d ' 0' <<< "$restarts")" ]; then
      { echo "===== previous run ====="
        k logs -n "$ns" "$pod" --all-containers --prefix --timestamps --tail=300 --previous; } >> "$f" 2>&1 < /dev/null
    fi
  done
fi

# ---- The exam itself (one server only) -------------------------------------------
if [ -n "$EXAM_ID" ]; then
  api=http://facilitator:3000/api/v1/exams
  save() {
    [ -s "$REPORT/$2" ] && return
    curl -fsS --max-time 30 "$api/$1" -o "$REPORT/$2" 2>> "$LOG" || { rm -f "$REPORT/$2"; echo "not saved: $2" >> "$LOG"; }
  }
  save "$EXAM_ID/report" REPORT.md
  save "$EXAM_ID/result" result.json
  save "$EXAM_ID/questions" questions.json
  save "$EXAM_ID/answers" answers.md
  if [ ! -s "$REPORT/exam.json" ]; then
    curl -fsS --max-time 30 "$api/current" 2>> "$LOG" | jq --arg id "$EXAM_ID" 'select(.id == $id)' > "$REPORT/exam.json" 2>> "$LOG"
    [ -s "$REPORT/exam.json" ] || rm -f "$REPORT/exam.json"
  fi
fi

# Hand the files to the owner of the host folder (on Linux they would stay root's)
chown -R --reference=/exam-reports "$REPORT" 2>/dev/null
echo "collect-exam-report: saved $HOST${cluster:+ (cluster $cluster)} to $REPORT"
exit 0

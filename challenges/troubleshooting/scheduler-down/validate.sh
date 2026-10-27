#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

healthz() { curl -sk --max-time 3 https://127.0.0.1:10259/healthz 2>/dev/null | grep -qx ok; }

wait_healthz() {  # the static Pod needs ~30-60s after a manifest fix
  local i
  for i in $(seq 1 18); do healthz && return 0; sleep 5; done
  return 1
}

# The mirror Pod's status can lag a few seconds behind, so only trust it once healthz answers.
scheduler_pod_ready() {
  local i
  healthz || return 1
  for i in $(seq 1 12); do
    [[ "$(jp pods kube-system '{.items[?(@.metadata.labels.component=="kube-scheduler")].status.conditions[?(@.type=="Ready")].status}')" == True ]] &&
      [[ "$(jp pods kube-system '{.items[?(@.metadata.labels.component=="kube-scheduler")].status.phase}')" == Running ]] && return 0
    sleep 5
  done
  return 1
}

all_scheduled() {
  local i total pending
  for i in $(seq 1 6); do
    total=$(kubectl -n "$NS" get pods -l app="$APP" --no-headers 2>/dev/null | grep -c .)
    pending=$(kubectl -n "$NS" get pods -l app="$APP" --field-selector=spec.nodeName= --no-headers 2>/dev/null | grep -c .)
    (( total >= REPLICAS && pending == 0 )) && return 0
    sleep 5
  done
  return 1
}

check    "kube-scheduler answers https://127.0.0.1:10259/healthz"  wait_healthz
check    "kube-scheduler Pod is Running and Ready"                 scheduler_pod_ready
check    "All Pods of $APP are scheduled to a node"                all_scheduled
check_sh "Deployment $APP has $REPLICAS Ready replicas" '
  wait_deploy "$NS" "$APP" 60s &&
  [[ "$(jp "deploy/$APP" "$NS" "{.status.readyReplicas}")" == "$REPLICAS" ]]
'
guard_sh "Deployment does not bypass the scheduler (no nodeName, default scheduler)" '
  [[ -z "$(jp "deploy/$APP" "$NS" "{.spec.template.spec.nodeName}")" ]] &&
  [[ "$(jp "deploy/$APP" "$NS" "{.spec.template.spec.schedulerName}")" =~ ^(default-scheduler)?$ ]]
'
guard_eq "Deployment still wants $REPLICAS replicas"  "$REPLICAS"  jp "deploy/$APP" "$NS" '{.spec.replicas}'

checks_done

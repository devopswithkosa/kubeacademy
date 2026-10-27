#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

healthz() { curl -sk --max-time 3 https://127.0.0.1:10257/healthz 2>/dev/null | grep -qx ok; }

wait_healthz() {  # the static Pod needs ~30-60s after a manifest fix
  local i
  for i in $(seq 1 18); do healthz && return 0; sleep 5; done
  return 1
}

# The mirror Pod's status can lag a few seconds behind, so only trust it once healthz answers.
kcm_pod_ready() {
  local i sel='.items[?(@.metadata.labels.component=="kube-controller-manager")]'
  healthz || return 1
  for i in $(seq 1 12); do
    [[ "$(jp pods kube-system "{$sel.status.conditions[?(@.type==\"Ready\")].status}")" == True ]] &&
      [[ "$(jp pods kube-system "{$sel.status.phase}")" == Running ]] && return 0
    sleep 5
  done
  return 1
}

check    "kube-controller-manager answers https://127.0.0.1:10257/healthz"  wait_healthz
check    "kube-controller-manager Pod is Running and Ready"                 kcm_pod_ready
check_sh "Deployment $APP has $REPLICAS available replicas" '
  wait_deploy "$NS" "$APP" 90s &&
  [[ "$(jp "deploy/$APP" "$NS" "{.status.availableReplicas}")" == "$REPLICAS" ]]
'
guard_eq "Deployment still wants $REPLICAS replicas"  "$REPLICAS"          jp "deploy/$APP" "$NS" '{.spec.replicas}'
guard_eq "Deployment image is unchanged"              nginx:1.27-alpine   jp "deploy/$APP" "$NS" '{.spec.template.spec.containers[0].image}'

checks_done

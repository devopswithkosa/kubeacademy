#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

WORKER=$(ka_worker)
CP=$(ka_controlplane)

# "<node> <Ready> <deletionTimestamp>" for every Pod of the app
pod_rows() {
  kubectl -n "$NS" get pods -l "app=$APP" \
    -o jsonpath='{range .items[*]}{.spec.nodeName}{" "}{.status.conditions[?(@.type=="Ready")].status}{" "}{.metadata.deletionTimestamp}{"\n"}{end}' 2>/dev/null
}
ready_on_cp() { pod_rows | awk -v n="$CP" '$1 == n && $2 == "True" && $3 == "" { c++ } END { print c + 0 }'; }

check_eq "$WORKER is cordoned (unschedulable)"     true  jp "node/$WORKER" "" '{.spec.unschedulable}'
check_sh "No $APP Pods are left on $WORKER" '
  rows=$(pod_rows); [[ -n "$rows" ]] && ! awk -v n="$WORKER" "\$1 == n { f = 1 } END { exit !f }" <<< "$rows"
'
check_sh "All $REPLICAS $APP Pods are Running and Ready on $CP" '
  for i in $(seq 1 12); do
    [[ "$(ready_on_cp)" == "$REPLICAS" ]] && exit 0
    sleep 5
  done
  exit 1
'

guard_eq "Deployment $APP still wants $REPLICAS replicas"  "$REPLICAS"  jp "deploy/$APP" "$NS" '{.spec.replicas}'
guard_sh "Deployment $APP still prefers $WORKER (unchanged)" '
  [[ "$(jp "deploy/$APP" "$NS" "{.spec.template.spec.affinity.nodeAffinity.preferredDuringSchedulingIgnoredDuringExecution[0].preference.matchExpressions[0].values[0]}")" == "$WORKER" ]]
'

checks_done

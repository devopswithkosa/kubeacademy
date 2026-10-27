#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

NS=drain-lab
W=$(ka_worker)
check_eq "$W is still cordoned" true jp "node/$W" "" '{.spec.unschedulable}'
check_sh "No drain-lab Pods left on $W" '
  for i in $(seq 1 12); do
    [[ -z "$(kubectl -n "$NS" get pods --field-selector "spec.nodeName=$W" -o name)" ]] && exit 0
    sleep 5
  done
  exit 1
'
check    "web is fully available again"   wait_deploy "$NS" web 90s
check_eq "web has 4 ready replicas" 4     jp deploy/web "$NS" '{.status.readyReplicas}'
check    "cache is available again"       wait_deploy "$NS" cache 90s

checks_done

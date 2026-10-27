#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

NS=drain-lab
W=$(ka_worker)
check_sh "$W is schedulable again" '[[ "$(jp "node/$W" "" "{.spec.unschedulable}")" != true ]]'
check    "web rollout finished"          wait_deploy "$NS" web 120s
check_sh "web has Pods on $W again" '
  [[ -n "$(kubectl -n "$NS" get pods -l app=web --field-selector "spec.nodeName=$W" -o name)" ]]
'

checks_done

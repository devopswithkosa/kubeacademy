#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

NS=hpa-lab
check_sh "CPU request is set (10m-50m)" '
  r=$(to_millicores "$(jp deploy/web "$NS" "{.spec.template.spec.containers[0].resources.requests.cpu}")")
  (( r >= 10 && r <= 50 ))
'
check    "Rollout finished"  wait_deploy "$NS" web 90s
check_sh "HPA reports a current CPU utilization" '
  for i in $(seq 1 18); do
    v=$(jp hpa/web "$NS" "{.status.currentMetrics[0].resource.current.averageUtilization}")
    [[ -n "$v" ]] && exit 0
    sleep 5
  done
  exit 1
'

checks_done

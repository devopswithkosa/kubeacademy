#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

NS=startup-lab
check_sh "The slow Pod has been restarted by liveness" '
  n=$(kubectl -n "$NS" get pods -l app=slow -o jsonpath="{.items[*].status.containerStatuses[0].restartCount}" | tr " " "\n" | sort -n | tail -1)
  [[ -n "$n" ]] && (( n >= 1 ))
'

checks_done

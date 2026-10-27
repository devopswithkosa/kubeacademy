#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

NS=emptydir-lab
check_sh "Container web has restarted at least once" '
  n=$(jp pod/shared "$NS" "{.status.containerStatuses[?(@.name==\"web\")].restartCount}")
  (( ${n:-0} >= 1 ))
'
check_sh "Pod shared is Ready again" 'kubectl -n "$NS" wait --for=condition=Ready pod/shared --timeout=60s'
check_eq "marker.txt survived the container restart" still-here \
  kubectl -n "$NS" exec shared -c web -- cat /usr/share/nginx/html/marker.txt

checks_done

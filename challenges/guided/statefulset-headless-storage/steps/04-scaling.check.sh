#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

NS=sts-lab
check_eq "StatefulSet web is scaled to 1" 1 jp statefulset/web "$NS" '{.spec.replicas}'
check_sh "Only web-0 is left" '
  for i in $(seq 1 12); do
    [[ "$(kubectl -n "$NS" get pods -l app=web -o jsonpath="{.items[*].metadata.name}")" == web-0 ]] && exit 0
    sleep 5
  done
  exit 1
'
check    "PVC www-web-1 was kept"   kubectl -n "$NS" get pvc www-web-1
check    "PVC www-web-2 exists (you scaled to 3 first)" kubectl -n "$NS" get pvc www-web-2

checks_done

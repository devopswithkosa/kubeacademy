#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

NS=hpa-lab
check_sh "A busybox load generator is Running" '
  kubectl -n "$NS" get pods --field-selector=status.phase=Running \
    -o jsonpath="{.items[*].spec.containers[*].image}" | grep -q busybox
'
check_sh "HPA scaled web beyond 1 replica" '
  for i in $(seq 1 24); do
    n=$(jp hpa/web "$NS" "{.status.desiredReplicas}")
    (( ${n:-0} > 1 )) && exit 0
    sleep 5
  done
  exit 1
'

checks_done

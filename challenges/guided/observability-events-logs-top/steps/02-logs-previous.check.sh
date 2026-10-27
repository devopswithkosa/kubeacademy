#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

NS=obs-lab
check_eq "worker has APP_MODE=batch" batch \
  jp deploy/worker "$NS" '{.spec.template.spec.containers[0].env[?(@.name=="APP_MODE")].value}'
check    "worker is available"  wait_deploy "$NS" worker 90s
check_sh "worker logs say it is running" '
  for i in $(seq 1 6); do
    kubectl -n "$NS" logs deploy/worker 2>/dev/null | grep -q "running in batch" && exit 0
    sleep 3
  done
  exit 1
'

checks_done

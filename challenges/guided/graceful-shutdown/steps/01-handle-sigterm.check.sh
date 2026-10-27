#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

NS=shutdown-lab
C='{.spec.template.spec.containers[0]'
check_match "worker traps SIGTERM" 'trap.*TERM' jp deploy/worker "$NS" "$C.command}$C.args}"
check       "Rollout finished"                  wait_deploy "$NS" worker 90s

checks_done

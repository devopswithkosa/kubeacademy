#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

NS=obs-lab
check_eq "frontend uses nginx:1.27-alpine" nginx:1.27-alpine \
  jp deploy/frontend "$NS" '{.spec.template.spec.containers[0].image}'
check    "frontend is available"  wait_deploy "$NS" frontend 90s

checks_done

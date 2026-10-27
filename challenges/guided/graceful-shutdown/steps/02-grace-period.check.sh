#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

NS=shutdown-lab
check_eq    "worker terminationGracePeriodSeconds is 60" 60 \
  jp deploy/worker "$NS" '{.spec.template.spec.terminationGracePeriodSeconds}'
check_match "worker still traps SIGTERM" 'trap.*TERM' \
  jp deploy/worker "$NS" '{.spec.template.spec.containers[0].command}{.spec.template.spec.containers[0].args}'
check       "Rollout finished" wait_deploy "$NS" worker 120s

checks_done

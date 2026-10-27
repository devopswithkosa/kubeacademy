#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

NS=probes-lab
check_eq "readiness path is back to /" / \
  jp deploy/api "$NS" '{.spec.template.spec.containers[0].readinessProbe.httpGet.path}'
check    "Rollout finished"                 wait_deploy "$NS" api 90s
check_eq "2 Pods available"  2              jp deploy/api "$NS" '{.status.availableReplicas}'

checks_done

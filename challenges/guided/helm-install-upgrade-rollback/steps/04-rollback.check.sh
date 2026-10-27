#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

NS=helm-lab
check_sh "Latest revision is a rollback" 'helm -n "$NS" history web --max 1 | grep -q "Rollback to"'
check_eq "Deployment web runs nginx:1.27-alpine again" nginx:1.27-alpine \
  jp deploy/web "$NS" '{.spec.template.spec.containers[0].image}'
check_eq "Still 3 replicas" 3 jp deploy/web "$NS" '{.spec.replicas}'
check    "Rollout finished"   wait_deploy "$NS" web 120s

checks_done

#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

NS=helm-lab
check_sh "Release web is deployed" 'helm -n "$NS" status web | grep -q "STATUS: deployed"'
check    "Deployment web is available"   wait_deploy "$NS" web 120s
check_eq "Runs nginx:1.27-alpine" nginx:1.27-alpine \
  jp deploy/web "$NS" '{.spec.template.spec.containers[0].image}'

checks_done

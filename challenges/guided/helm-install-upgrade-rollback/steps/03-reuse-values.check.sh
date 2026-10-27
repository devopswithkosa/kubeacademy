#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

NS=helm-lab
check_sh "Release web is at revision 3 or later" '
  r=$(helm -n "$NS" status web | sed -n "s/^REVISION: *//p"); (( ${r:-0} >= 3 ))
'
check_eq "Deployment web runs nginx:1.27.3-alpine" nginx:1.27.3-alpine \
  jp deploy/web "$NS" '{.spec.template.spec.containers[0].image}'
check_eq "Still 3 replicas (values were reused)" 3 jp deploy/web "$NS" '{.spec.replicas}'
check    "Rollout finished"   wait_deploy "$NS" web 120s

checks_done

#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

NS=helm-lab
check_sh "Release web is at revision 2 or later" '
  r=$(helm -n "$NS" status web | sed -n "s/^REVISION: *//p"); (( ${r:-0} >= 2 ))
'
check_sh "User-supplied value replicaCount=3" 'helm -n "$NS" get values web | grep -qE "^replicaCount: 3$"'
check    "Deployment web rolled out"   wait_deploy "$NS" web 120s
check_eq "Deployment web has 3 ready replicas" 3 jp deploy/web "$NS" '{.status.readyReplicas}'

checks_done

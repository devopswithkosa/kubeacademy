#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

NS=affinity-lab
A='{.spec.template.spec.affinity.podAntiAffinity.preferredDuringSchedulingIgnoredDuringExecution[0]'
check_eq "Preferred anti-affinity on kubernetes.io/hostname" kubernetes.io/hostname \
  jp deploy/web "$NS" "$A.podAffinityTerm.topologyKey}"
check_sh "The rule selects the web Pods" '
  [[ "$(jp deploy/web "$NS" "$A.podAffinityTerm.labelSelector}")" == *web* ]]
'
check_eq "4 replicas"          4 jp deploy/web "$NS" '{.spec.replicas}'
check    "Rollout finished"      wait_deploy "$NS" web 90s
check_eq "4 Pods available"    4 jp deploy/web "$NS" '{.status.availableReplicas}'

checks_done

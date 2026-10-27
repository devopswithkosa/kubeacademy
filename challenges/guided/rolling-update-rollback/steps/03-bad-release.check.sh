#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

NS=rollout-lab
check_sh "The Deployment points at a broken image" '
  i=$(jp deploy/web "$NS" "{.spec.template.spec.containers[0].image}")
  [[ -n "$i" && ! "$i" =~ ^nginx:1\.2[67]-alpine$ ]]
'
check_match "A new Pod cannot pull its image" 'ErrImagePull|ImagePullBackOff|InvalidImageName' \
  jp pods "$NS" '{.items[*].status.containerStatuses[*].state.waiting.reason}'
check_eq "All 4 old Pods are still available" 4 jp deploy/web "$NS" '{.status.availableReplicas}'

checks_done

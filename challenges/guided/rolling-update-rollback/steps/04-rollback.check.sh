#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

NS=rollout-lab
check_eq "Image is back to nginx:1.27-alpine" nginx:1.27-alpine \
  jp deploy/web "$NS" '{.spec.template.spec.containers[0].image}'
check    "Rollout finished"                 wait_deploy "$NS" web 120s
check_eq "4 Pods available"  4              jp deploy/web "$NS" '{.status.availableReplicas}'
check_sh "No Pod is stuck pulling an image" '
  ! jp pods "$NS" "{.items[*].status.containerStatuses[*].state.waiting.reason}" | grep -qE "ErrImagePull|ImagePullBackOff"
'

checks_done

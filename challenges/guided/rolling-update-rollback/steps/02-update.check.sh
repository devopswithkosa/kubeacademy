#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

NS=rollout-lab
check_eq "Image is nginx:1.27-alpine" nginx:1.27-alpine jp deploy/web "$NS" '{.spec.template.spec.containers[0].image}'
check_sh "change-cause was updated for this release" '
  c=$(jp deploy/web "$NS" "{.metadata.annotations.kubernetes\.io/change-cause}")
  [[ -n "$c" && "$c" != "initial release nginx:1.26-alpine" ]]
'
check    "Rollout finished"           wait_deploy "$NS" web 120s
check_eq "4 updated replicas" 4       jp deploy/web "$NS" '{.status.updatedReplicas}'

checks_done

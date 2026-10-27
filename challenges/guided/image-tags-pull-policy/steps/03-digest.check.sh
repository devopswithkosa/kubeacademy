#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

NS=images-lab
check_match "web image is pinned by digest" '^([a-z0-9./-]+/)?nginx(:[A-Za-z0-9._-]+)?@sha256:[0-9a-f]{64}$' \
  jp deploy/web "$NS" '{.spec.template.spec.containers[0].image}'
check       "Rollout finished"          wait_deploy "$NS" web 120s
check_eq    "2 Pods available"        2 jp deploy/web "$NS" '{.status.availableReplicas}'

checks_done

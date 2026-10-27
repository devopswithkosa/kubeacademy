#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

NS=labels-lab
TL='{.spec.template.metadata.labels.app\.kubernetes\.io/'
check_eq "Deployment has app.kubernetes.io/name=frontend" frontend jp deploy/frontend "$NS" '{.metadata.labels.app\.kubernetes\.io/name}'
check_eq "Pod template name=frontend"       frontend jp deploy/frontend "$NS" "${TL}name}"
check_eq "Pod template component=web"       web      jp deploy/frontend "$NS" "${TL}component}"
check_eq "Pod template part-of=shop"        shop     jp deploy/frontend "$NS" "${TL}part-of}"
check_eq "Pod template managed-by=kubectl"  kubectl  jp deploy/frontend "$NS" "${TL}managed-by}"
check_eq "Selector is unchanged (app=frontend)" frontend jp deploy/frontend "$NS" '{.spec.selector.matchLabels.app}'
check    "Rollout finished"                          wait_deploy "$NS" frontend 90s

checks_done

#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

NS=labels-lab
TL='{.spec.template.metadata.labels.app\.kubernetes\.io/'
check_eq "Deployment has app.kubernetes.io/name=backend" backend jp deploy/backend "$NS" '{.metadata.labels.app\.kubernetes\.io/name}'
check_eq "Pod template name=backend"        backend jp deploy/backend "$NS" "${TL}name}"
check_eq "Pod template component=api"       api     jp deploy/backend "$NS" "${TL}component}"
check_eq "Pod template part-of=shop"        shop    jp deploy/backend "$NS" "${TL}part-of}"
check    "Rollout finished"                          wait_deploy "$NS" backend 90s
check_sh "4 running Pods match app.kubernetes.io/part-of=shop" '
  [[ $(kubectl -n "$NS" get pods -l app.kubernetes.io/part-of=shop --field-selector=status.phase=Running --no-headers | wc -l) -ge 4 ]]
'

checks_done

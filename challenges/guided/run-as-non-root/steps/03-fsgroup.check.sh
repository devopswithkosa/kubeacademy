#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

NS=nonroot-lab
check_eq "Pod securityContext fsGroup is 2000" 2000 jp deploy/web "$NS" '{.spec.template.spec.securityContext.fsGroup}'
check_eq "A volume is mounted at /data" /data \
  jp deploy/web "$NS" '{.spec.template.spec.containers[0].volumeMounts[?(@.mountPath=="/data")].mountPath}'
check    "Rollout finished" wait_deploy "$NS" web 90s
check_eq "/data is group-owned by 2000" 2000 kubectl -n "$NS" exec deploy/web -- stat -c %g /data
check_eq "The non-root process can write to /data" ok \
  kubectl -n "$NS" exec deploy/web -- sh -c 'touch /data/lab-check && echo ok'

checks_done

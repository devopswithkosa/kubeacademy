#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

NS=probes-lab
P='{.spec.template.spec.containers[0].livenessProbe'
check_eq "livenessProbe path is /"              /   jp deploy/api "$NS" "$P.httpGet.path}"
check_eq "livenessProbe initialDelaySeconds 10" 10  jp deploy/api "$NS" "$P.initialDelaySeconds}"
check_eq "livenessProbe periodSeconds 10"       10  jp deploy/api "$NS" "$P.periodSeconds}"
check_eq "livenessProbe failureThreshold 3"     3   jp deploy/api "$NS" "$P.failureThreshold}"
check    "Rollout finished"                         wait_deploy "$NS" api 90s

checks_done

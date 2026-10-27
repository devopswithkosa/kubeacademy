#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

NS=probes-lab
P='{.spec.template.spec.containers[0].readinessProbe'
check_eq "readinessProbe path is /"     /   jp deploy/api "$NS" "$P.httpGet.path}"
check_eq "readinessProbe port is 80"    80  jp deploy/api "$NS" "$P.httpGet.port}"
check_eq "readinessProbe period is 5s"  5   jp deploy/api "$NS" "$P.periodSeconds}"
check    "Rollout finished"                 wait_deploy "$NS" api 90s

checks_done

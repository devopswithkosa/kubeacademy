#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

NS=probes-lab
check_eq "readiness path is now /healthz" /healthz \
  jp deploy/api "$NS" '{.spec.template.spec.containers[0].readinessProbe.httpGet.path}'
check_eq "liveness path is still /" / \
  jp deploy/api "$NS" '{.spec.template.spec.containers[0].livenessProbe.httpGet.path}'
check_sh "A Pod is Running but not Ready" '
  kubectl -n "$NS" get pods -l app=api --no-headers | grep -E "0/1 +Running" -q
'
check_sh "The Service still has ready endpoints (old Pods)" '
  [[ -n "$(kubectl -n "$NS" get endpoints api -o jsonpath="{.subsets[*].addresses[*].ip}")" ]]
'

checks_done

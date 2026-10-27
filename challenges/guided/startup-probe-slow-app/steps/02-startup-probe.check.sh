#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

NS=startup-lab
P='{.spec.template.spec.containers[0]'
check_sh "startupProbe is configured" '[[ -n "$(jp deploy/slow "$NS" "$P.startupProbe}")" ]]'
check_sh "startupProbe allows at least 40s to boot" '
  d=$(jp deploy/slow "$NS" "$P.startupProbe.initialDelaySeconds}")
  p=$(jp deploy/slow "$NS" "$P.startupProbe.periodSeconds}")
  f=$(jp deploy/slow "$NS" "$P.startupProbe.failureThreshold}")
  (( ${d:-0} + ${p:-10} * ${f:-3} >= 40 ))
'
check_sh "livenessProbe is still there" '[[ -n "$(jp deploy/slow "$NS" "$P.livenessProbe}")" ]]'
check_sh "livenessProbe has no huge initialDelaySeconds (<= 10)" '
  d=$(jp deploy/slow "$NS" "$P.livenessProbe.initialDelaySeconds}"); (( ${d:-0} <= 10 ))
'
check    "Rollout finished"  wait_deploy "$NS" slow 120s
check_sh "The new Pod is Ready with 0 restarts" '
  kubectl -n "$NS" get pods -l app=slow --no-headers \
    -o custom-columns=D:.metadata.deletionTimestamp,R:.status.containerStatuses[0].restartCount,READY:.status.containerStatuses[0].ready \
    | awk "\$1==\"<none>\" && \$2==0 && \$3==\"true\" {ok=1} END {exit !ok}"
'

checks_done

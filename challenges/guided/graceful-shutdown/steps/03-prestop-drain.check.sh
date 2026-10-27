#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

NS=shutdown-lab
H='{.spec.template.spec.containers[0].lifecycle.preStop'
check_sh "web has a preStop hook that sleeps" '
  s=$(jp deploy/web "$NS" "$H.sleep.seconds}")
  e=$(jp deploy/web "$NS" "$H.exec.command}")
  [[ "${s:-0}" -ge 1 || "$e" == *sleep* ]]
'
check_sh "Grace period is longer than the preStop sleep" '
  g=$(jp deploy/web "$NS" "{.spec.template.spec.terminationGracePeriodSeconds}")
  s=$(jp deploy/web "$NS" "$H.sleep.seconds}")
  e=$(jp deploy/web "$NS" "$H.exec.command}")
  [[ -z "$s" ]] && s=$(grep -oE "sleep +[0-9]+" <<<"$e" | grep -oE "[0-9]+" | head -1)
  (( ${g:-30} > ${s:-0} ))
'
check    "Rollout finished" wait_deploy "$NS" web 90s

checks_done

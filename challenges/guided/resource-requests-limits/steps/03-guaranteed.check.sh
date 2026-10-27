#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

NS=qos-lab
R='{.spec.template.spec.containers[0].resources'
live_qos() {
  kubectl -n "$NS" get pods -l app=web --no-headers \
    -o custom-columns=D:.metadata.deletionTimestamp,Q:.status.qosClass | awk '$1=="<none>" {print $2}'
}
check_sh "CPU limit equals the CPU request" '
  rq=$(to_millicores "$(jp deploy/web "$NS" "$R.requests.cpu}")")
  li=$(to_millicores "$(jp deploy/web "$NS" "$R.limits.cpu}")")
  (( rq > 0 && rq == li ))
'
check_sh "Memory limit equals the memory request" '
  rq=$(to_mebibytes "$(jp deploy/web "$NS" "$R.requests.memory}")")
  li=$(to_mebibytes "$(jp deploy/web "$NS" "$R.limits.memory}")")
  (( rq > 0 && rq == li ))
'
check    "Rollout finished"            wait_deploy "$NS" web 90s
check_sh "All web Pods are Guaranteed" '
  q=$(live_qos); [[ -n "$q" ]] && ! grep -qvx Guaranteed <<<"$q"
'

checks_done

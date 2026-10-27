#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

NS=qos-lab
R='{.spec.template.spec.containers[0].resources'
live_qos() {
  kubectl -n "$NS" get pods -l app=web --no-headers \
    -o custom-columns=D:.metadata.deletionTimestamp,Q:.status.qosClass | awk '$1=="<none>" {print $2}'
}
check_sh "CPU request is 100m"     '[[ "$(to_millicores "$(jp deploy/web "$NS" "$R.requests.cpu}")")" == 100 ]]'
check_sh "Memory request is 64Mi"  '[[ "$(to_mebibytes "$(jp deploy/web "$NS" "$R.requests.memory}")")" == 64 ]]'
check    "Rollout finished"        wait_deploy "$NS" web 90s
check_sh "web Pods are Burstable or better" '
  q=$(live_qos); [[ -n "$q" ]] && ! grep -qx BestEffort <<<"$q"
'

checks_done

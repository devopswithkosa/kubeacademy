#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

NS=limits-lab
R='{.spec.containers[0].resources'
check    "Pod plain exists" kubectl -n "$NS" get pod plain
check_sh "plain got cpu request 100m"    '[[ $(to_millicores "$(jp pod/plain "$NS" "$R.requests.cpu}")") == 100 ]]'
check_sh "plain got memory request 64Mi" '[[ $(to_mebibytes "$(jp pod/plain "$NS" "$R.requests.memory}")") == 64 ]]'
check_sh "plain got cpu limit 200m"      '[[ $(to_millicores "$(jp pod/plain "$NS" "$R.limits.cpu}")") == 200 ]]'
check_sh "plain got memory limit 128Mi"  '[[ $(to_mebibytes "$(jp pod/plain "$NS" "$R.limits.memory}")") == 128 ]]'

checks_done

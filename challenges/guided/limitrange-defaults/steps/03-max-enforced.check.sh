#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

NS=limits-lab
R='{.spec.containers[0].resources'
check    "Pod greedy exists" kubectl -n "$NS" get pod greedy
check_sh "greedy cpu limit is 500m"     '[[ $(to_millicores "$(jp pod/greedy "$NS" "$R.limits.cpu}")") == 500 ]]'
check_sh "greedy memory limit is 256Mi" '[[ $(to_mebibytes "$(jp pod/greedy "$NS" "$R.limits.memory}")") == 256 ]]'
check_sh "greedy cpu request was copied from the limit (500m)" \
  '[[ $(to_millicores "$(jp pod/greedy "$NS" "$R.requests.cpu}")") == 500 ]]'
check    "greedy is Ready" kubectl -n "$NS" wait --for=condition=Ready pod/greedy --timeout=60s

checks_done

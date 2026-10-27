#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

NS=quota-lab
R='{.spec.template.spec.containers[0].resources'
check_sh "cpu request is 100m"    '[[ $(to_millicores "$(jp deploy/shop "$NS" "$R.requests.cpu}")") == 100 ]]'
check_sh "memory request is 64Mi" '[[ $(to_mebibytes "$(jp deploy/shop "$NS" "$R.requests.memory}")") == 64 ]]'
check_sh "cpu limit is 200m"      '[[ $(to_millicores "$(jp deploy/shop "$NS" "$R.limits.cpu}")") == 200 ]]'
check_sh "memory limit is 128Mi"  '[[ $(to_mebibytes "$(jp deploy/shop "$NS" "$R.limits.memory}")") == 128 ]]'
check    "Rollout finished" wait_deploy "$NS" shop 90s
check_eq "2 Pods available" 2 jp deploy/shop "$NS" '{.status.availableReplicas}'

checks_done

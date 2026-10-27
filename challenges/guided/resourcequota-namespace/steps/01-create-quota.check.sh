#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

NS=quota-lab
hard() { jp resourcequota/team-quota "$NS" "{.spec.hard.$1}"; }
check    "ResourceQuota team-quota exists" kubectl -n "$NS" get resourcequota team-quota
check_sh "requests.cpu is 1"      '[[ $(to_millicores "$(hard "requests\.cpu")") == 1000 ]]'
check_sh "requests.memory is 1Gi" '[[ $(to_mebibytes "$(hard "requests\.memory")") == 1024 ]]'
check_sh "limits.cpu is 2"        '[[ $(to_millicores "$(hard "limits\.cpu")") == 2000 ]]'
check_sh "limits.memory is 2Gi"   '[[ $(to_mebibytes "$(hard "limits\.memory")") == 2048 ]]'
check_eq "pods is 5" 5 hard pods

checks_done
